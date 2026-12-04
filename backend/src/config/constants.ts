/**
 * Fixed technical constants of the backend.
 *
 * Values that users or admins can change (thresholds, defaults) never belong here:
 * they come from user preferences or the system_defaults table.
 */

/** Base path of every REST endpoint (SRS 5.3 conventions). */
export const API_BASE_PATH = '/api/v1';

/** REST routes, relative to API_BASE_PATH (SRS 5.3). */
export const ApiRoute = {
  /** API-01 */
  HEALTH: '/health',
  /** API-02, API-03 */
  ME: '/me',
  /** API-04 */
  ME_PREFERENCES: '/me/preferences',
  /** API-05 */
  ME_CONSENT: '/me/consent',
  /** API-06 */
  CONTACTS: '/contacts',
  /** API-07, API-08 */
  CONTACT: '/contacts/:id',
  /** API-09 */
  INVITES_ACCEPT: '/invites/accept',
  /** API-10 */
  JOURNEY: '/journeys/:id',
  /** API-11 */
  RISK_EVENT: '/risk-events/:id',
  /** API-14 */
  INCIDENTS: '/incidents',
  /** API-12 */
  INCIDENT: '/incidents/:id',
  /** API-13 */
  INCIDENT_EVIDENCE: '/incidents/:id/evidence/:evidenceId',
  /** API-15, API-16 */
  INCIDENT_SHARE: '/incidents/:id/shares/:contactId',
  /** API-17 */
  SHARED_INCIDENTS: '/shared-incidents',
  /** API-18, API-20 */
  INCIDENT_ALERTS: '/incidents/:id/alerts',
  /** API-19 */
  EMERGENCY_ALERT: '/emergency-alerts/:id',
  /** API-21 */
  EMERGENCIES: '/emergencies',
  /** Prefix of the admin endpoints API-27 to API-35; every one needs the admin claim (CON-5). */
  ADMIN: '/admin',
} as const;

/**
 * Scheme of the sign-in token in `Authorization: Bearer <token>` (SRS 5.3). Schemes are
 * case-insensitive, so it is compared in lower case.
 */
export const BEARER_AUTHORIZATION_SCHEME = 'bearer';

/** Firebase custom claim that gives an account the admin role (CON-5, ADR-6). */
export const ADMIN_CLAIM = 'admin';

/**
 * Longest endpoint text kept in a security log entry (SRS 4.4 SecurityLog, SEC-8). A
 * rejected request can carry any path, so longer ones are cut to keep entries small.
 */
export const SECURITY_LOG_ENDPOINT_MAX_LENGTH = 200;

/** Phone numbers are E.164 (CLAUDE.md §4 item 13); the database checks the same pattern. */
export const E164_PHONE_NUMBER_PATTERN = /^\+[1-9][0-9]{1,14}$/;

/** Coordinates are decimal degrees (SRS 4.4); the database checks the same ranges. */
export const COORDINATE_RANGES = {
  latitude: { min: -90, max: 90 },
  longitude: { min: -180, max: 180 },
} as const;

/**
 * Allowed range of each safety preference and system default, in the SRS 4.4 units
 * (DECISIONS A5.1 to A5.4). The database checks the same ranges.
 */
export const SAFETY_PREFERENCE_RANGES = {
  safetyCheckTimeoutSeconds: { min: 15, max: 300 },
  routeDeviationMeters: { min: 50, max: 1000 },
  delayThresholdMinutes: { min: 5, max: 120 },
  lowBatteryPercent: { min: 5, max: 50 },
} as const;

/**
 * Invite codes (DECISIONS A5.10): 8 characters from capital letters and digits without
 * the look-alikes 0/O and 1/I. The database checks the same format.
 */
export const INVITE_CODE_ALPHABET = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
export const INVITE_CODE_LENGTH = 8;
export const INVITE_CODE_PATTERN = new RegExp(
  `^[${INVITE_CODE_ALPHABET}]{${String(INVITE_CODE_LENGTH)}}$`,
);

/**
 * Longest accepted value of free-text request fields. The SRS sets no limits; these only
 * keep oversized requests out (DECISIONS D-013).
 */
export const TextLimit = {
  PERSON_NAME: 100,
  DESTINATION_NAME: 200,
  INCIDENT_DETAIL: 2000,
  APP_VERSION: 50,
  FCM_TOKEN: 4096,
  ALERT_FAILURE_REASON: 500,
} as const;

/** Largest value of a PostgreSQL integer column, such as an alert's attempt count. */
export const MAX_DATABASE_INTEGER = 2_147_483_647;

/** Signals that stop the server gracefully (`docker stop` sends SIGTERM). */
export const SHUTDOWN_SIGNALS = ['SIGTERM', 'SIGINT'] as const;

/** Highest valid TCP port number. */
export const MAX_TCP_PORT = 65_535;

/**
 * Field names whose values are always replaced in logs, at the top level and one level
 * down (SEC-8, SED-18). This is a safety net: code must not pass these values to the
 * logger at all. Add the field names of any new module that handles such data.
 */
export const REDACTED_LOG_FIELDS = [
  'authorization',
  'token',
  'idToken',
  'pushToken',
  'fcmToken',
  'deviceToken',
  'password',
  'passphrase',
  'latitude',
  'longitude',
  'location',
  'latestLocation',
  'destinationName',
  'destinationLatitude',
  'destinationLongitude',
  'text',
] as const;

/**
 * Data field that names the event of a push, so the app knows what to show (DECISIONS
 * D-016). The app shows the notification itself, in the user's language (DECISIONS A3.10).
 */
export const PUSH_EVENT_DATA_KEY = 'event';
