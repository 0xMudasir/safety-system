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
} as const;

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
  'password',
  'passphrase',
  'latitude',
  'longitude',
  'location',
] as const;
