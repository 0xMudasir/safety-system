import { assertNewOrOwnedBy } from '../../core/auth/ownership.ts';
import { AppError } from '../../core/errors/app-error.ts';
import { ErrorCode } from '../../core/errors/error-code.ts';
import { ErrorMessage } from '../../core/errors/error-message.ts';
import type { TimePeriod } from '../../core/time-period.ts';
import type {
  TurnCredentialIssuer,
  TurnCredentials,
} from '../../integrations/turn/turn-credential-issuer.ts';
import type { ContactsService } from '../contacts/contacts.service.ts';
import type { StoredIncident } from '../incidents/incidents.model.ts';
import type { IncidentsService } from '../incidents/incidents.service.ts';
import type { VoiceSession, VoiceSessionInput, VoiceSessionTotals } from './voice.model.ts';
import type { VoiceSessionsRepository } from './voice.repository.ts';

export interface VoiceServiceDependencies {
  readonly sessions: VoiceSessionsRepository;
  readonly incidentsService: IncidentsService;
  readonly contactsService: ContactsService;
  readonly turnCredentials: TurnCredentialIssuer;
}

/**
 * SOS voice (M5): TURN credentials, voice session records and who may take part. Only
 * the user whose emergency it is and their active contacts authorized for SOS voice may
 * join a session or record one (FR-29, FR-30, FR-31). No audio passes through or stays on
 * the server (PRV-2).
 */
export class VoiceService {
  private readonly sessions: VoiceSessionsRepository;
  private readonly incidentsService: IncidentsService;
  private readonly contactsService: ContactsService;
  private readonly turnCredentials: TurnCredentialIssuer;

  constructor(dependencies: VoiceServiceDependencies) {
    this.sessions = dependencies.sessions;
    this.incidentsService = dependencies.incidentsService;
    this.contactsService = dependencies.contactsService;
    this.turnCredentials = dependencies.turnCredentials;
  }

  /** API-22: short-lived credentials for the TURN relay (FR-29, SED-10, DECISIONS A5.11). */
  issueTurnCredentials(userId: string): TurnCredentials {
    return this.turnCredentials.issue(userId);
  }

  /**
   * API-23: stores a voice session's start and outcome (FR-28, FR-33). Its incident must
   * be synced first (400), and the user must be allowed to use its voice session (403).
   */
  async saveSession(
    userId: string,
    sessionId: string,
    session: VoiceSessionInput,
  ): Promise<VoiceSession> {
    assertNewOrOwnedBy(await this.sessions.findStarterId(sessionId), userId);
    const incident = await this.incidentsService.findIncident(session.incidentId);
    if (incident === undefined) {
      throw new AppError(ErrorCode.VALIDATION_FAILED, ErrorMessage.VOICE_INCIDENT_NOT_SYNCED);
    }
    await this.assertMayUseVoice(userId, incident);
    const saved = await this.sessions.save(userId, sessionId, session);
    if (saved === undefined) {
      throw new AppError(ErrorCode.VALIDATION_FAILED, ErrorMessage.VOICE_SESSION_OF_OTHER_INCIDENT);
    }
    return saved;
  }

  /**
   * Signaling `join`: 404 for an unknown incident, 403 for anyone not allowed to take
   * part (FR-29), and 400 once the emergency has ended (FR-28).
   */
  async authorizeJoin(userId: string, incidentId: string): Promise<void> {
    const incident = await this.incidentsService.findIncident(incidentId);
    if (incident === undefined) {
      throw new AppError(ErrorCode.NOT_FOUND, ErrorMessage.INCIDENT_NOT_FOUND);
    }
    await this.assertMayUseVoice(userId, incident);
    if (incident.endedAt !== null) {
      throw new AppError(ErrorCode.VALIDATION_FAILED, ErrorMessage.EMERGENCY_ENDED);
    }
  }

  /** API-31: voice session outcomes for the admin statistics; never audio (PRV-2). */
  countOutcomes(period: TimePeriod): Promise<VoiceSessionTotals> {
    return this.sessions.countOutcomes(period);
  }

  private async assertMayUseVoice(userId: string, incident: StoredIncident): Promise<void> {
    if (incident.ownerUserId === userId) {
      return;
    }
    if (!(await this.contactsService.isVoiceAuthorized(incident.ownerUserId, userId))) {
      throw new AppError(ErrorCode.FORBIDDEN, ErrorMessage.VOICE_NOT_AUTHORIZED);
    }
  }
}
