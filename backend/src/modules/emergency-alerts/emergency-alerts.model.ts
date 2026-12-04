import type { LatestLocation } from '../incidents/incidents.model.ts';

/** SRS 4.4 EmergencyAlert.channel. The server sends push alerts; the phone sends SMS (BR-5). */
export const AlertChannel = {
  PUSH: 'push',
  SMS: 'sms',
} as const;
export type AlertChannel = (typeof AlertChannel)[keyof typeof AlertChannel];

/** SRS 4.4 EmergencyAlert.status (FR-27). Pending: the result is not known yet. */
export const AlertStatus = {
  PENDING: 'pending',
  SUCCESSFUL: 'successful',
  FAILED: 'failed',
  RETRYING: 'retrying',
} as const;
export type AlertStatus = (typeof AlertStatus)[keyof typeof AlertStatus];

/** Statuses that follow a failed attempt, so they may carry a failure reason (FR-25). */
export const STATUSES_AFTER_FAILURE: readonly AlertStatus[] = [
  AlertStatus.FAILED,
  AlertStatus.RETRYING,
];

/** Why the server could not send a push alert (failureReason, DECISIONS D-017). */
export const PushFailureReason = {
  /** The contact's phone hasn't registered for pushes (no fcmToken, API-03). */
  NO_DEVICE_TOKEN: 'no_device_token',
  /** The push service refused the message, for example an expired token. */
  PUSH_REFUSED: 'push_refused',
} as const;
export type PushFailureReason = (typeof PushFailureReason)[keyof typeof PushFailureReason];

/**
 * API-18: one request from the phone to alert the selected contacts. The location is all
 * set, or all null when the phone has no location yet, so the alert is never held back.
 */
export interface PushAlertRequest {
  /** Generated on the phone; a resent request has the same ID and sends nothing again. */
  readonly alertId: string;
  readonly latitude: number | null;
  readonly longitude: number | null;
  readonly accuracyMeters: number | null;
}

/** An SMS alert the phone sent, as the phone syncs its status (API-19, FR-23). */
export interface SmsAlertInput {
  readonly incidentId: string;
  readonly trustedContactId: string;
  readonly status: AlertStatus;
  readonly attemptCount: number;
  readonly lastAttemptAt: Date | null;
  readonly failureReason: string | null;
}

/** One alert to one trusted contact for one incident (SRS 4.4 EmergencyAlert). */
export interface EmergencyAlert {
  readonly id: string;
  readonly incidentId: string;
  readonly trustedContactId: string;
  readonly channel: AlertChannel;
  readonly status: AlertStatus;
  readonly attemptCount: number;
  readonly lastAttemptAt: Date | null;
  readonly failureReason: string | null;
  readonly createdAt: Date;
}

/** API-18: where the push alert to one contact stands. */
export interface ContactAlertStatus {
  readonly trustedContactId: string;
  readonly emergencyAlertId: string;
  readonly status: AlertStatus;
}

/** API-21: an emergency as a contact selected for SOS sharing sees it (FR-24, BR-7). */
export interface Emergency {
  readonly userName: string;
  readonly incidentId: string;
  readonly startedAt: Date;
  /** The latest location only; null until the phone syncs one. */
  readonly latestLocation: LatestLocation | null;
}

/**
 * API-31: alert totals for the admin statistics. Sent: at least one attempt was made.
 * Retried: more than one attempt was needed. Successful and failed: the alert's status.
 */
export interface AlertTotals {
  readonly sent: number;
  readonly successful: number;
  readonly failed: number;
  readonly retried: number;
}
