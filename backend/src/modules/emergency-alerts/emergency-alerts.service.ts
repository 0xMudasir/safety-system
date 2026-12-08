import { assertNewOrOwnedBy, assertSyncedAndOwnedBy } from '../../core/auth/ownership.ts';
import { AppError } from '../../core/errors/app-error.ts';
import { ErrorCode } from '../../core/errors/error-code.ts';
import { ErrorMessage } from '../../core/errors/error-message.ts';
import type { Logger } from '../../core/logging/logger.ts';
import type { TimePeriod } from '../../core/time-period.ts';
import { requireRow } from '../../db/query-runner.ts';
import { PushEvent, type PushSender } from '../../integrations/push/push-sender.ts';
import type { SosRecipient } from '../contacts/contacts.model.ts';
import type { ContactsService } from '../contacts/contacts.service.ts';
import type { IncidentsService } from '../incidents/incidents.service.ts';
import type { UsersService } from '../users/users.service.ts';
import {
  PushFailureReason,
  type AlertTotals,
  type ContactAlertStatus,
  type Emergency,
  type EmergencyAlert,
  type PushAlertRequest,
  type SmsAlertInput,
} from './emergency-alerts.model.ts';
import type { EmergencyAlertsRepository } from './emergency-alerts.repository.ts';

export interface EmergencyAlertsServiceDependencies {
  readonly alerts: EmergencyAlertsRepository;
  readonly incidentsService: IncidentsService;
  readonly contactsService: ContactsService;
  readonly usersService: UsersService;
  readonly pushSender: PushSender;
  readonly logger: Logger;
}

/** A push the server could not send, with the error of the push service if there was one. */
interface PushFailure {
  readonly reason: PushFailureReason;
  readonly error?: unknown;
}

/** Push data values are text; the location is left out when the phone has none. */
function toPushData(
  incidentId: string,
  ownerName: string,
  request: PushAlertRequest,
): Record<string, string> {
  const { latitude, longitude, accuracyMeters } = request;
  const location =
    latitude === null || longitude === null || accuracyMeters === null
      ? {}
      : {
          latitude: String(latitude),
          longitude: String(longitude),
          accuracyMeters: String(accuracyMeters),
        };
  return { incidentId, ownerName, ...location };
}

/** Emergency alerts to trusted contacts and what contacts see (API-18 to API-21, M4). */
export class EmergencyAlertsService {
  private readonly alerts: EmergencyAlertsRepository;
  private readonly incidentsService: IncidentsService;
  private readonly contactsService: ContactsService;
  private readonly usersService: UsersService;
  private readonly pushSender: PushSender;
  private readonly logger: Logger;

  constructor(dependencies: EmergencyAlertsServiceDependencies) {
    this.alerts = dependencies.alerts;
    this.incidentsService = dependencies.incidentsService;
    this.contactsService = dependencies.contactsService;
    this.usersService = dependencies.usersService;
    this.pushSender = dependencies.pushSender;
    this.logger = dependencies.logger;
  }

  /**
   * API-18: pushes the alert to every active contact selected for SOS sharing, and to no
   * one else (FR-22, FR-26, BR-6). A contact who has already received it, by push or by
   * an SMS the phone sent and synced (API-19), or a resent request (same alertId), gets
   * nothing more (FR-25); such a contact's entry is the alert that reached them. A push
   * that fails is stored as failed with its reason and does not stop the others (FR-26,
   * FR-27, SED-12).
   */
  async sendPushAlerts(
    userId: string,
    incidentId: string,
    request: PushAlertRequest,
  ): Promise<ContactAlertStatus[]> {
    const incident = await this.incidentsService.requireOwnIncident(userId, incidentId);
    if (incident.endedAt !== null) {
      throw new AppError(ErrorCode.VALIDATION_FAILED, ErrorMessage.EMERGENCY_ENDED);
    }
    const recipients = await this.contactsService.listSosRecipients(userId);
    if (recipients.length === 0) {
      throw new AppError(ErrorCode.NO_SELECTED_CONTACTS, ErrorMessage.NO_SELECTED_CONTACTS);
    }
    const [owner, deviceTokens] = await Promise.all([
      this.usersService.requireProfile(userId),
      this.usersService.findPushTokens(recipients.map((recipient) => recipient.contactUserId)),
    ]);
    const data = toPushData(incidentId, owner.name, request);
    const failures = await Promise.all(
      recipients.map((recipient) =>
        this.attemptPush(
          incidentId,
          request.alertId,
          recipient,
          deviceTokens.get(recipient.contactUserId),
          data,
        ),
      ),
    );
    this.logFailures(incidentId, failures);
    return this.readStatuses(incidentId, recipients);
  }

  /**
   * API-19: stores the status of an SMS alert the phone sent (FR-23, FR-27). Its incident
   * and contact must be synced first (400) and be the user's own (403).
   */
  async saveSmsAlert(
    userId: string,
    alertId: string,
    alert: SmsAlertInput,
  ): Promise<EmergencyAlert> {
    assertNewOrOwnedBy(await this.alerts.findOwnerId(alertId), userId);
    assertSyncedAndOwnedBy(
      await this.incidentsService.findOwnerId(alert.incidentId),
      userId,
      ErrorMessage.ALERT_INCIDENT_NOT_SYNCED,
    );
    assertSyncedAndOwnedBy(
      await this.contactsService.findOwnerId(alert.trustedContactId),
      userId,
      ErrorMessage.ALERT_CONTACT_NOT_SYNCED,
    );
    const saved = await this.alerts.saveSms(alertId, alert);
    if (saved === undefined) {
      throw new AppError(ErrorCode.VALIDATION_FAILED, ErrorMessage.ALERT_ID_OF_OTHER_ALERT);
    }
    return saved;
  }

  /** API-20: every alert of the user's incident, push and SMS, oldest first (FR-27). */
  async listIncidentAlerts(userId: string, incidentId: string): Promise<EmergencyAlert[]> {
    await this.incidentsService.requireOwnIncident(userId, incidentId);
    return this.alerts.listByIncident(incidentId);
  }

  /**
   * API-21: for the signed-in contact, the emergencies going on now of the users who
   * selected them for SOS sharing, newest first, with the latest location only and no
   * typed details (FR-24, BR-7).
   */
  async listEmergencies(contactUserId: string): Promise<Emergency[]> {
    const ownerUserIds = await this.contactsService.listSosSenderUserIds(contactUserId);
    const [incidents, names] = await Promise.all([
      this.incidentsService.listActiveIncidents(ownerUserIds),
      this.usersService.findNames(ownerUserIds),
    ]);
    return incidents.map((incident) => ({
      userName: requireRow(names.get(incident.ownerUserId), 'Reading the user name'),
      incidentId: incident.id,
      startedAt: incident.startedAt,
      latestLocation: incident.latestLocation,
    }));
  }

  /** One contact's attempt: undefined when it was sent or when no push was due. */
  private async attemptPush(
    incidentId: string,
    alertId: string,
    recipient: SosRecipient,
    deviceToken: string | undefined,
    data: Record<string, string>,
  ): Promise<PushFailure | undefined> {
    const emergencyAlertId = await this.alerts.startPushAttempt(
      incidentId,
      recipient.contactId,
      alertId,
    );
    if (emergencyAlertId === undefined) {
      return undefined;
    }
    const failure = await this.push(deviceToken, data);
    await this.alerts.finishPushAttempt(emergencyAlertId, alertId, failure?.reason ?? null);
    return failure;
  }

  private async push(
    deviceToken: string | undefined,
    data: Record<string, string>,
  ): Promise<PushFailure | undefined> {
    if (deviceToken === undefined) {
      return { reason: PushFailureReason.NO_DEVICE_TOKEN };
    }
    try {
      await this.pushSender.send({ deviceToken, event: PushEvent.EMERGENCY_ALERT, data });
      return undefined;
    } catch (error) {
      return { reason: PushFailureReason.PUSH_REFUSED, error };
    }
  }

  /** SED-12: failed pushes are logged at WARN, with counts and reasons only (SEC-8). */
  private logFailures(incidentId: string, results: readonly (PushFailure | undefined)[]): void {
    const failures = results.filter((result) => result !== undefined);
    if (failures.length === 0) {
      return;
    }
    this.logger.warn('Some emergency alert pushes were not sent', {
      incidentId,
      failed: failures.length,
      reasons: [...new Set(failures.map((failure) => failure.reason))],
      err: failures.find((failure) => failure.error !== undefined)?.error,
    });
  }

  private async readStatuses(
    incidentId: string,
    recipients: readonly SosRecipient[],
  ): Promise<ContactAlertStatus[]> {
    const alerts = await this.alerts.listContactAlerts(
      incidentId,
      recipients.map((recipient) => recipient.contactId),
    );
    const alertsByContact = new Map(alerts.map((alert) => [alert.trustedContactId, alert]));
    return recipients.map((recipient) => {
      const alert = requireRow(
        alertsByContact.get(recipient.contactId),
        "Reading the contact's alert",
      );
      return {
        trustedContactId: recipient.contactId,
        emergencyAlertId: alert.id,
        status: alert.status,
      };
    });
  }

  /** API-31: alert totals for the admin statistics; never who or where (PRV-1). */
  countTotals(period: TimePeriod): Promise<AlertTotals> {
    return this.alerts.countTotals(period);
  }
}
