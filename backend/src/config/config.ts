import { z } from 'zod';
import { LogLevel } from '../core/logging/logger.ts';
import { MAX_TCP_PORT, TURN_SHARED_SECRET_MIN_LENGTH, TURN_URL_PATTERN } from './constants.ts';

export const NodeEnvironment = {
  DEVELOPMENT: 'development',
  TEST: 'test',
  PRODUCTION: 'production',
} as const;
export type NodeEnvironment = (typeof NodeEnvironment)[keyof typeof NodeEnvironment];

/** Every environment variable the backend reads. All are required; none has a default. */
const environmentSchema = z.object({
  NODE_ENV: z.enum(NodeEnvironment),
  PORT: z.coerce.number().int().positive().max(MAX_TCP_PORT),
  LOG_LEVEL: z.enum(LogLevel),
  DATABASE_URL: z.url({ protocol: /^postgres(ql)?$/ }),
  FIREBASE_SERVICE_ACCOUNT_PATH: z.string().trim().min(1),
  TURN_SHARED_SECRET: z.string().trim().min(TURN_SHARED_SECRET_MIN_LENGTH),
  TURN_URLS: z
    .string()
    .transform((value) => value.split(',').map((url) => url.trim()))
    .pipe(z.tuple([z.string().regex(TURN_URL_PATTERN)], z.string().regex(TURN_URL_PATTERN))),
  ADMIN_DASHBOARD_ORIGIN: z
    .url({ protocol: /^https?$/ })
    .refine((value) => URL.canParse(value) && new URL(value).origin === value),
});

export interface AppConfig {
  readonly nodeEnvironment: NodeEnvironment;
  readonly port: number;
  readonly logLevel: LogLevel;
  /** PostgreSQL connection string; it holds the password, so it is never logged. */
  readonly databaseUrl: string;
  /**
   * Path to the Firebase service account key (JSON) that verifies sign-in tokens and sets
   * the admin claim (SI-1, CON-5). The file is a secret: it stays out of Git and images.
   */
  readonly firebaseServiceAccountPath: string;
  readonly turn: TurnConfig;
  /**
   * The web address the admin dashboard is served from, for example
   * http://localhost:5173. Browsers may call the admin API only from there (A2.5).
   */
  readonly adminDashboardOrigin: string;
}

/** The TURN relay for SOS voice (API-22, SED-10). */
export interface TurnConfig {
  /** coturn's static-auth-secret; a secret that never leaves the server. */
  readonly sharedSecret: string;
  /**
   * The TURN server addresses the phones use, for example turn:203.0.113.5:3478. The
   * health check (API-30) connects to the first one.
   */
  readonly urls: readonly [string, ...string[]];
}

export class ConfigError extends Error {
  override readonly name = 'ConfigError';
}

/**
 * Reads and validates the environment once, at start-up. A missing or invalid value
 * throws, so the server refuses to start. The error names the variables but never
 * repeats their values, which may be secrets.
 */
export function loadConfig(environment: Readonly<Record<string, string | undefined>>): AppConfig {
  const result = environmentSchema.safeParse(environment);
  if (!result.success) {
    const variableNames = new Set(result.error.issues.map((issue) => String(issue.path[0])));
    throw new ConfigError(
      `Missing or invalid environment variables: ${[...variableNames].join(', ')}`,
    );
  }
  return {
    nodeEnvironment: result.data.NODE_ENV,
    port: result.data.PORT,
    logLevel: result.data.LOG_LEVEL,
    databaseUrl: result.data.DATABASE_URL,
    firebaseServiceAccountPath: result.data.FIREBASE_SERVICE_ACCOUNT_PATH,
    turn: { sharedSecret: result.data.TURN_SHARED_SECRET, urls: result.data.TURN_URLS },
    adminDashboardOrigin: result.data.ADMIN_DASHBOARD_ORIGIN,
  };
}
