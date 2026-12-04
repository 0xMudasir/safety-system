import { assertNewOrOwnedBy, assertOwnedBy } from '../../core/auth/ownership.ts';
import { AppError } from '../../core/errors/app-error.ts';
import { ErrorCode } from '../../core/errors/error-code.ts';
import { ErrorMessage } from '../../core/errors/error-message.ts';
import { requireRow } from '../../db/query-runner.ts';
import { ContactStatus } from '../contacts/contacts.model.ts';
import type { ContactsService } from '../contacts/contacts.service.ts';
import type { UsersService } from '../users/users.service.ts';
import type { EvidenceRepository } from './evidence.repository.ts';
import type { IncidentSharesRepository } from './incident-shares.repository.ts';
import type {
  ActiveIncident,
  Evidence,
  EvidenceInput,
  Incident,
  IncidentInput,
  IncidentShare,
  OwnIncident,
  SharedIncident,
  StoredIncident,
} from './incidents.model.ts';
import type { IncidentsRepository } from './incidents.repository.ts';
import type { UserSafeNotification } from './user-safe-notification.ts';

export interface IncidentsServiceDependencies {
  readonly incidents: IncidentsRepository;
  readonly evidence: EvidenceRepository;
  readonly shares: IncidentSharesRepository;
  readonly usersService: UsersService;
  readonly contactsService: ContactsService;
  readonly userSafeNotification: UserSafeNotification;
}

/** Emergency incidents, their evidence and who may see them (API-12 to API-17). */
export class IncidentsService {
  private readonly incidents: IncidentsRepository;
  private readonly evidence: EvidenceRepository;
  private readonly shares: IncidentSharesRepository;
  private readonly usersService: UsersService;
  private readonly contactsService: ContactsService;
  private readonly userSafeNotification: UserSafeNotification;

  constructor(dependencies: IncidentsServiceDependencies) {
    this.incidents = dependencies.incidents;
    this.evidence = dependencies.evidence;
    this.shares = dependencies.shares;
    this.usersService = dependencies.usersService;
    this.contactsService = dependencies.contactsService;
    this.userSafeNotification = dependencies.userSafeNotification;
  }

  /** The incident with its owner, or undefined if the server doesn't have it. */
  findIncident(incidentId: string): Promise<StoredIncident | undefined> {
    return this.incidents.findById(incidentId);
  }

  /** The owner of a synced incident, or undefined if the server doesn't have it. */
  findOwnerId(incidentId: string): Promise<string | undefined> {
    return this.incidents.findOwnerId(incidentId);
  }

  /**
   * API-12: stores the incident. The first time its end arrives, the contacts selected for
   * SOS sharing are told the user is safe (FR-1). The trigger and start never change and
   * the end is set once, so a resend, or a later different end, changes nothing (BR-13,
   * CLAUDE.md §4 item 4). Another user's ID is refused (403).
   */
  async saveIncident(
    userId: string,
    incidentId: string,
    incident: IncidentInput,
  ): Promise<Incident> {
    const owner = await this.usersService.requireProfile(userId);
    assertNewOrOwnedBy(await this.incidents.findOwnerId(incidentId), userId);
    await this.incidents.create(userId, incidentId, incident);
    const endedNow =
      incident.endedAt !== null && (await this.incidents.end(userId, incidentId, incident.endedAt));
    if (endedNow) {
      await this.userSafeNotification.send(owner, incidentId);
    }
    return requireRow(await this.incidents.findOwn(userId, incidentId), 'Reading the incident');
  }

  /**
   * API-13: stores a location or a typed detail of the user's own incident (FR-36, FR-38).
   * Evidence never changes, so a resend returns the stored evidence (BR-13).
   */
  async saveEvidence(
    userId: string,
    incidentId: string,
    evidenceId: string,
    evidence: EvidenceInput,
  ): Promise<Evidence> {
    await this.requireOwnIncident(userId, incidentId);
    const storedIncidentId = await this.evidence.findIncidentId(evidenceId);
    if (storedIncidentId !== undefined && storedIncidentId !== incidentId) {
      await this.requireOwnIncident(userId, storedIncidentId);
      throw new AppError(ErrorCode.VALIDATION_FAILED, ErrorMessage.EVIDENCE_OF_OTHER_INCIDENT);
    }
    await this.evidence.create(incidentId, evidenceId, evidence);
    const stored = await this.evidence.findById(evidenceId);
    return requireRow(
      stored?.incidentId === incidentId ? stored : undefined,
      'Reading the evidence',
    );
  }

  /**
   * API-14: the user's incidents, newest first, each with its evidence and shares; used to
   * restore a new phone and for the privacy overview (FR-41, FR-54).
   */
  async listOwnIncidents(userId: string): Promise<OwnIncident[]> {
    const [incidents, evidence, shares] = await Promise.all([
      this.incidents.listByUser(userId),
      this.evidence.listByUser(userId),
      this.shares.listByUser(userId),
    ]);
    const evidenceByIncident = Map.groupBy(evidence, (item) => item.incidentId);
    const sharesByIncident = Map.groupBy(shares, (share) => share.incidentId);
    return incidents.map((incident) => ({
      ...incident,
      evidence: evidenceByIncident.get(incident.id) ?? [],
      shares: (sharesByIncident.get(incident.id) ?? []).map(({ contactId, sharedAt }) => ({
        contactId,
        sharedAt,
      })),
    }));
  }

  /**
   * API-15: lets one of the user's active trusted contacts see the incident (FR-40, BR-8).
   * Sharing it again keeps the first share (BR-13).
   */
  async shareIncident(
    userId: string,
    incidentId: string,
    contactId: string,
  ): Promise<IncidentShare> {
    await this.requireOwnIncident(userId, incidentId);
    const contact = await this.contactsService.requireOwnContact(userId, contactId);
    if (contact.status !== ContactStatus.ACTIVE) {
      throw new AppError(ErrorCode.VALIDATION_FAILED, ErrorMessage.CONTACT_NOT_ACTIVE);
    }
    await this.shares.create(incidentId, contactId);
    return requireRow(await this.shares.find(incidentId, contactId), 'Reading the share');
  }

  /**
   * API-16: the contact can no longer see the incident (FR-40, FR-54). An incident that
   * isn't shared with the contact is already in that state, so this succeeds (BR-13).
   */
  async stopSharing(userId: string, incidentId: string, contactId: string): Promise<void> {
    await this.requireOwnIncident(userId, incidentId);
    await this.contactsService.requireOwnContact(userId, contactId);
    await this.shares.delete(incidentId, contactId);
  }

  /**
   * API-17: the incidents shared with the signed-in contact, newest first, with their
   * evidence (FR-40). A contact can see them but not change them.
   */
  async listSharedIncidents(contactUserId: string): Promise<SharedIncident[]> {
    const linkIds = await this.contactsService.listLinkIdsForContact(contactUserId);
    const [incidents, evidence] = await Promise.all([
      this.incidents.listSharedThrough(linkIds),
      this.evidence.listSharedThrough(linkIds),
    ]);
    const ownerNames = await this.usersService.findNames(
      incidents.map((incident) => incident.ownerUserId),
    );
    const evidenceByIncident = Map.groupBy(evidence, (item) => item.incidentId);
    return incidents.map(({ ownerUserId, ...incident }) => ({
      ...incident,
      ownerName: requireRow(ownerNames.get(ownerUserId), 'Reading the incident owner'),
      evidence: evidenceByIncident.get(incident.id) ?? [],
    }));
  }

  /**
   * The emergencies of these users that haven't ended, newest first, each with its latest
   * location only (API-21, FR-24). No typed details are read.
   */
  async listActiveIncidents(ownerUserIds: readonly string[]): Promise<ActiveIncident[]> {
    const incidents = await this.incidents.listActiveByUsers(ownerUserIds);
    const latestLocations = await this.evidence.findLatestLocations(
      incidents.map((incident) => incident.id),
    );
    return incidents.map((incident) => ({
      ...incident,
      latestLocation: latestLocations.get(incident.id) ?? null,
    }));
  }

  /** The user's own incident: 404 if the server has no such incident, 403 if it is another user's. */
  async requireOwnIncident(userId: string, incidentId: string): Promise<StoredIncident> {
    const incident = await this.incidents.findById(incidentId);
    if (incident === undefined) {
      throw new AppError(ErrorCode.NOT_FOUND, ErrorMessage.INCIDENT_NOT_FOUND);
    }
    assertOwnedBy(incident.ownerUserId, userId);
    return incident;
  }
}
