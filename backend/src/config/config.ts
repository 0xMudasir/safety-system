import { z } from 'zod';
import { LogLevel } from '../core/logging/logger.ts';
import { MAX_TCP_PORT } from './constants.ts';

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
  };
}
