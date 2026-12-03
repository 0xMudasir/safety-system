import { assertNewOrOwnedBy, assertOwnedBy } from '../../core/auth/ownership.ts';
import { AppError } from '../../core/errors/app-error.ts';
import { ErrorCode } from '../../core/errors/error-code.ts';
import { ErrorMessage } from '../../core/errors/error-message.ts';
import type { IncidentsService } from '../incidents/incidents.service.ts';
import type { JourneysService } from '../journeys/journeys.service.ts';
import type { UsersService } from '../users/users.service.ts';
import type { RiskEvent, RiskEventInput } from './risk-events.model.ts';
import type { RiskEventsRepository } from './risk-events.repository.ts';

/**
 * A journey or incident that a risk event points to must already be on the server (400
 * otherwise) and belong to the same user (403 otherwise, SED-2).
 */
function assertLinkable(
  ownerId: string | undefined,
  userId: string,
  notSyncedMessage: string,
): void {
  if (ownerId === undefined) {
    throw new AppError(ErrorCode.VALIDATION_FAILED, notSyncedMessage);
  }
  assertOwnedBy(ownerId, userId);
}

/** Risk event and safety-check outcome sync (FR-5, FR-19, FR-21, BR-13). */
export class RiskEventsService {
  private readonly repository: RiskEventsRepository;
  private readonly usersService: UsersService;
  private readonly journeysService: JourneysService;
  private readonly incidentsService: IncidentsService;

  constructor(
    repository: RiskEventsRepository,
    usersService: UsersService,
    journeysService: JourneysService,
    incidentsService: IncidentsService,
  ) {
    this.repository = repository;
    this.usersService = usersService;
    this.journeysService = journeysService;
    this.incidentsService = incidentsService;
  }

  /**
   * API-11: stores the risk event; a resend overwrites it with the latest outcome, so a
   * retried sync never makes a duplicate (BR-13, REL-5). The phone syncs records in the
   * order it made them, so a linked journey or incident is already here.
   */
  async saveRiskEvent(
    userId: string,
    riskEventId: string,
    riskEvent: RiskEventInput,
  ): Promise<RiskEvent> {
    await this.usersService.requireProfile(userId);
    assertNewOrOwnedBy(await this.repository.findOwnerId(riskEventId), userId);
    if (riskEvent.journeyId !== null) {
      assertLinkable(
        await this.journeysService.findOwnerId(riskEvent.journeyId),
        userId,
        ErrorMessage.JOURNEY_NOT_SYNCED,
      );
    }
    if (riskEvent.incidentId !== null) {
      assertLinkable(
        await this.incidentsService.findOwnerId(riskEvent.incidentId),
        userId,
        ErrorMessage.INCIDENT_NOT_SYNCED,
      );
    }
    return this.repository.save(userId, riskEventId, riskEvent);
  }
}
