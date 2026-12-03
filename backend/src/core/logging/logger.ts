import { pino, type DestinationStream, type LoggerOptions } from 'pino';
import { REDACTED_LOG_FIELDS } from '../../config/constants.ts';

/** The only log levels the system uses (SRS 4.6). */
export const LogLevel = {
  ERROR: 'error',
  WARN: 'warn',
  INFO: 'info',
} as const;
export type LogLevel = (typeof LogLevel)[keyof typeof LogLevel];

/**
 * Extra structured fields for a log entry. Pass a caught error under the `err` key.
 * Never pass locations, incident text, passwords, tokens or passphrases (SEC-8).
 */
export type LogContext = Readonly<Record<string, unknown>>;

export interface Logger {
  info(message: string, context?: LogContext): void;
  warn(message: string, context?: LogContext): void;
  error(message: string, context?: LogContext): void;
}

const REDACTION_CENSOR = '[REDACTED]';

export interface SerializedError {
  readonly type: string;
  readonly message?: string;
  readonly stack?: string | undefined;
}

/**
 * Keeps only an error's name, message and stack. Other fields are dropped because they
 * can hold request data; for example, a database error's `detail` repeats column values.
 */
export function serializeError(error: unknown): SerializedError {
  if (error instanceof Error) {
    return { type: error.name, message: error.message, stack: error.stack };
  }
  return { type: typeof error };
}

/**
 * Creates the structured JSON logger: ISO 8601 UTC timestamps, level names, redacted
 * sensitive fields. Writes to stdout unless a destination is given (tests pass one).
 */
export function createLogger(level: LogLevel, destination?: DestinationStream): Logger {
  const options: LoggerOptions = {
    level,
    timestamp: pino.stdTimeFunctions.isoTime,
    formatters: { level: (label) => ({ level: label }) },
    redact: {
      paths: REDACTED_LOG_FIELDS.flatMap((field) => [field, `*.${field}`]),
      censor: REDACTION_CENSOR,
    },
    serializers: { err: serializeError },
  };
  const logger = destination === undefined ? pino(options) : pino(options, destination);

  return {
    info: (message, context = {}) => {
      logger.info(context, message);
    },
    warn: (message, context = {}) => {
      logger.warn(context, message);
    },
    error: (message, context = {}) => {
      logger.error(context, message);
    },
  };
}
