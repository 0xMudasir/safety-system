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
  /** API-24, API-25, API-26 */
  ME_PROFILE_BACKUP: '/me/profile-backup',
  /** API-06 */
  CONTACTS: '/contacts',
  /** API-07, API-08 */
  CONTACT: '/contacts/:id',
  /** API-09 */
  INVITES_ACCEPT: '/invites/accept',
  /** API-36 (D-031) */
  INVITES_PREVIEW: '/invites/preview',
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
  /** API-22 */
  TURN_CREDENTIALS: '/voice/turn-credentials',
  /** API-23 */
  VOICE_SESSION: '/voice-sessions/:id',
  /** The OpenAPI document (MNT-3); public, and served in development only. */
  DOCS: '/docs',
  /** Prefix of the admin endpoints API-27 to API-35; every one needs the admin claim (CON-5). */
  ADMIN: '/admin',
} as const;

/** Admin routes, relative to API_BASE_PATH + ApiRoute.ADMIN (SRS 5.3). */
export const AdminRoute = {
  /** API-27 */
  USERS: '/users',
  /** API-28, API-29 */
  USER: '/users/:id',
  /** API-30 */
  HEALTH: '/health',
  /** API-31 */
  STATS: '/stats',
  /** API-32 */
  SECURITY_LOGS: '/security-logs',
  /** API-33 */
  ACTIVITY_LOG: '/activity-log',
  /** API-34, API-35 */
  DEFAULTS: '/defaults',
} as const;

/** Admin lists (API-27, API-32, API-33) come in pages of this many entries, newest first. */
export const ADMIN_PAGE_SIZE = 50;

/** Highest page number accepted, so the offset of a page stays a small number. */
export const ADMIN_MAX_PAGE = 10_000;

/**
 * Admins see phone numbers masked to the last 4 digits (PRV-1), as "****" and the digits.
 * The mask has a fixed length, so it doesn't reveal how long the number is.
 */
export const MASKED_PHONE = { PREFIX: '****', VISIBLE_DIGITS: 4 } as const;

/** Security and admin activity logs are kept 90 days (SRS 4.4, SEC-8). */
export const LOG_RETENTION_DAYS = 90;

/** How long one component health check may take before it counts as down (API-30). */
export const HEALTH_CHECK_TIMEOUT_MILLISECONDS = 3000;

/**
 * When the scheduled jobs run (DECISIONS A2.6), as cron expressions in UTC: the health check
 * every 5 minutes (AVL-1, SED-17) and the log retention once a day at 03:00 (SRS 4.4).
 */
export const JobSchedule = {
  HEALTH_CHECK: '*/5 * * * *',
  LOG_RETENTION: '0 3 * * *',
} as const;
export type JobSchedule = (typeof JobSchedule)[keyof typeof JobSchedule];

/** The time zone of the job schedules. */
export const JOB_TIME_ZONE = 'UTC';

/** The ports TURN and TURNS addresses use when they name none (RFC 7065). */
export const TURN_DEFAULT_PORT = { turn: 3478, turns: 5349 } as const;

/**
 * The query of a Socket.IO handshake over HTTP long-polling (Engine.IO protocol 4). The
 * signaling health check asks for one, as a client would (API-30).
 */
export const SIGNALING_HANDSHAKE_QUERY = '?EIO=4&transport=polling';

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
  /** WebRTC session description of an offer or answer (SRS 5.3 Voice Signaling). */
  SDP: 20_000,
  ICE_CANDIDATE: 1000,
  SDP_MID: 100,
  /** A Socket.IO connection ID. */
  PEER_ID: 100,
  /** The admin user search (API-27). */
  ADMIN_SEARCH: 100,
  /** A Firebase UID, which is also users.id; Firebase allows up to 128 characters. */
  USER_ID: 128,
} as const;

/**
 * Where the Socket.IO server for SOS voice signaling listens, under the API base path so
 * one proxy rule covers REST and WebSockets (SRS 5.3 Voice Signaling).
 */
export const SIGNALING_PATH = `${API_BASE_PATH}/socket.io`;

/** Largest signaling message accepted; an SDP offer is a few kilobytes. */
export const SIGNALING_MAX_MESSAGE_BYTES = 64 * 1024;

/** The security log names a refused socket event as "SOCKET <event>" (SEC-8). */
export const SOCKET_ENDPOINT_PREFIX = 'SOCKET';

/** The security log entry for a refused socket connection: "SOCKET connect". */
export const SOCKET_CONNECT_EVENT = 'connect';

/** One Socket.IO room per incident's voice session: "incident:<incident ID>". */
export const VOICE_ROOM_PREFIX = 'incident:';

/** How long TURN credentials stay valid: 1 hour (DECISIONS A5.11, API-22). */
export const TURN_CREDENTIAL_LIFETIME_SECONDS = 3600;

/** A TURN or TURNS server address, with an optional query such as ?transport=tcp. */
export const TURN_URL_PATTERN = /^turns?:[^\s,]+$/;

/** Shortest accepted TURN shared secret; infra/.env suggests 64 hex characters. */
export const TURN_SHARED_SECRET_MIN_LENGTH = 16;

/**
 * Accepted size of the two parts of a learned-profile backup, in bytes once decoded from
 * base64 (API-24; DECISIONS D-019). The SRS sets no limit. The ciphertext limit keeps the
 * request under the 100 KB JSON body limit; recheck it at R4, when the profile format is
 * known. The salt is at least 16 bytes, the size A5.12 uses.
 */
export const PROFILE_BACKUP_BYTE_RANGES = {
  backupCiphertext: { min: 1, max: 64 * 1024 },
  keyDerivationSalt: { min: 16, max: 64 },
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
  'credential',
  'sdp',
  'candidate',
  'backupCiphertext',
  'keyDerivationSalt',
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
