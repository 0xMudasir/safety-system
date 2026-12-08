import { z } from 'zod';
import { requireRow, type QueryRunner } from '../../db/query-runner.ts';
import type { TimePeriod } from '../../core/time-period.ts';
import { sql } from '../../db/sql.ts';
import {
  AlertChannel,
  AlertStatus,
  type AlertTotals,
  type EmergencyAlert,
  type PushFailureReason,
  type SmsAlertInput,
} from './emergency-alerts.model.ts';

const alertRow = z.object({
  id: z.string(),
  incident_id: z.string(),
  trusted_contact_id: z.string(),
  channel: z.enum(AlertChannel),
  status: z.enum(AlertStatus),
  attempt_count: z.int(),
  last_attempt_at: z.date().nullable(),
  failure_reason: z.string().nullable(),
  created_at: z.date(),
});

const idRow = z.object({ id: z.string() });

const totalsRow = z.object({
  sent: z.int(),
  successful: z.int(),
  failed: z.int(),
  retried: z.int(),
});

const ownerRow = z.object({ user_id: z.string() });

function toEmergencyAlert(row: z.output<typeof alertRow>): EmergencyAlert {
  return {
    id: row.id,
    incidentId: row.incident_id,
    trustedContactId: row.trusted_contact_id,
    channel: row.channel,
    status: row.status,
    attemptCount: row.attempt_count,
    lastAttemptAt: row.last_attempt_at,
    failureReason: row.failure_reason,
    createdAt: row.created_at,
  };
}

/** SQL for the emergency_alerts table (SRS 4.4 EmergencyAlert). */
export class EmergencyAlertsRepository {
  private readonly database: QueryRunner;

  constructor(database: QueryRunner) {
    this.database = database;
  }

  /** The user whose incident the alert belongs to, or undefined for an unknown alert. */
  async findOwnerId(id: string): Promise<string | undefined> {
    const row = await this.database.one(
      sql`
        SELECT incidents.user_id FROM emergency_alerts
        JOIN incidents ON incidents.id = emergency_alerts.incident_id
        WHERE emergency_alerts.id = ${id}
      `,
      ownerRow,
    );
    return row?.user_id;
  }

  /**
   * Starts a push attempt to one contact for this request (alertId) and returns the
   * alert's ID; undefined when no push may be sent, because the contact has already
   * received the alert, by push or by an SMS the phone sent (FR-25), or this request has
   * already tried (API-18). It is one statement, so a resent request, or two at the same
   * time, never sends twice. The server makes the ID of a new push alert, since it
   * creates the alert (DECISIONS D-017).
   */
  async startPushAttempt(
    incidentId: string,
    trustedContactId: string,
    alertId: string,
  ): Promise<string | undefined> {
    const row = await this.database.one(
      sql`
        INSERT INTO emergency_alerts (
          id, incident_id, trusted_contact_id, channel, status, attempt_count, last_attempt_at,
          alert_id
        )
        SELECT
          gen_random_uuid(), ${incidentId}, ${trustedContactId}, ${AlertChannel.PUSH},
          ${AlertStatus.PENDING}, 1, now(), ${alertId}
        WHERE NOT EXISTS (
          SELECT 1 FROM emergency_alerts AS sms
          WHERE sms.incident_id = ${incidentId}
            AND sms.trusted_contact_id = ${trustedContactId}
            AND sms.channel = ${AlertChannel.SMS}
            AND sms.status = ${AlertStatus.SUCCESSFUL}
        )
        ON CONFLICT (incident_id, trusted_contact_id) WHERE channel = ${AlertChannel.PUSH}
        DO UPDATE SET
          status = EXCLUDED.status,
          attempt_count = emergency_alerts.attempt_count + 1,
          last_attempt_at = EXCLUDED.last_attempt_at,
          failure_reason = NULL,
          alert_id = EXCLUDED.alert_id
        WHERE emergency_alerts.status <> ${AlertStatus.SUCCESSFUL}
          AND emergency_alerts.alert_id <> EXCLUDED.alert_id
        RETURNING id
      `,
      idRow,
    );
    return row?.id;
  }

  /** Records the result of the attempt, unless a later request has started another. */
  async finishPushAttempt(
    id: string,
    alertId: string,
    failureReason: PushFailureReason | null,
  ): Promise<void> {
    const status = failureReason === null ? AlertStatus.SUCCESSFUL : AlertStatus.FAILED;
    await this.database.execute(sql`
      UPDATE emergency_alerts SET status = ${status}, failure_reason = ${failureReason}
      WHERE id = ${id} AND alert_id = ${alertId}
    `);
  }

  /**
   * Each contact's alert of the incident, at most one per contact: the one that reached
   * them (a push before an SMS), or else their push alert. A contact an SMS reached has
   * no push alert when no push was due (FR-25).
   */
  async listContactAlerts(
    incidentId: string,
    trustedContactIds: readonly string[],
  ): Promise<EmergencyAlert[]> {
    const rows = await this.database.many(
      sql`
        SELECT DISTINCT ON (trusted_contact_id) * FROM emergency_alerts
        WHERE incident_id = ${incidentId}
          AND trusted_contact_id = ANY(${trustedContactIds}::uuid[])
          AND (channel = ${AlertChannel.PUSH} OR status = ${AlertStatus.SUCCESSFUL})
        ORDER BY trusted_contact_id,
          status = ${AlertStatus.SUCCESSFUL} DESC,
          channel = ${AlertChannel.PUSH} DESC,
          created_at DESC
      `,
      alertRow,
    );
    return rows.map(toEmergencyAlert);
  }

  /** Every alert of the incident, oldest first. */
  async listByIncident(incidentId: string): Promise<EmergencyAlert[]> {
    const rows = await this.database.many(
      sql`
        SELECT * FROM emergency_alerts
        WHERE incident_id = ${incidentId}
        ORDER BY created_at, id
      `,
      alertRow,
    );
    return rows.map(toEmergencyAlert);
  }

  /**
   * Stores the SMS alert or its new status; the latest sync wins (BR-13). An existing ID
   * is updated only when it is an SMS alert of the same incident and contact, so the
   * phone can't turn one alert into another; undefined when it isn't.
   */
  async saveSms(id: string, alert: SmsAlertInput): Promise<EmergencyAlert | undefined> {
    const row = await this.database.one(
      sql`
        INSERT INTO emergency_alerts (
          id, incident_id, trusted_contact_id, channel, status, attempt_count, last_attempt_at,
          failure_reason
        ) VALUES (
          ${id}, ${alert.incidentId}, ${alert.trustedContactId}, ${AlertChannel.SMS},
          ${alert.status}, ${alert.attemptCount}, ${alert.lastAttemptAt}, ${alert.failureReason}
        )
        ON CONFLICT (id) DO UPDATE SET
          status = EXCLUDED.status,
          attempt_count = EXCLUDED.attempt_count,
          last_attempt_at = EXCLUDED.last_attempt_at,
          failure_reason = EXCLUDED.failure_reason
        WHERE emergency_alerts.channel = EXCLUDED.channel
          AND emergency_alerts.incident_id = EXCLUDED.incident_id
          AND emergency_alerts.trusted_contact_id = EXCLUDED.trusted_contact_id
        RETURNING *
      `,
      alertRow,
    );
    return row && toEmergencyAlert(row);
  }

  /** API-31: totals of the alerts created in the period, push and SMS together. */
  async countTotals(period: TimePeriod): Promise<AlertTotals> {
    const row = await this.database.one(
      sql`
        SELECT count(*) FILTER (WHERE attempt_count > 0)::integer AS sent,
               count(*) FILTER (WHERE status = ${AlertStatus.SUCCESSFUL})::integer AS successful,
               count(*) FILTER (WHERE status = ${AlertStatus.FAILED})::integer AS failed,
               count(*) FILTER (WHERE attempt_count > 1)::integer AS retried
          FROM emergency_alerts
         WHERE (${period.from}::timestamptz IS NULL OR created_at >= ${period.from})
           AND (${period.to}::timestamptz IS NULL OR created_at <= ${period.to})
      `,
      totalsRow,
    );
    return requireRow(row, 'Counting the alerts');
  }
}
