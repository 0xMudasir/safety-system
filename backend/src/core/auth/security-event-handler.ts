import type { ErrorRequestHandler, Request } from 'express';
import { AppError } from '../errors/app-error.ts';
import { ErrorCode } from '../errors/error-code.ts';
import type { Logger } from '../logging/logger.ts';
import { findSignedInUser } from './signed-in-user.ts';
import {
  SecurityEventType,
  type SecurityEvent,
  type SecurityEventRecorder,
} from './security-event.ts';

/** Which rejections are security events (SRS 5.3: 401 and 403 are "logged, SEC-8"). */
const SECURITY_EVENT_BY_ERROR_CODE: Partial<Record<ErrorCode, SecurityEventType>> = {
  [ErrorCode.UNAUTHENTICATED]: SecurityEventType.INVALID_TOKEN,
  [ErrorCode.FORBIDDEN]: SecurityEventType.UNAUTHORIZED_REQUEST,
};

/** The security event type of a rejection: 401 and 403 only; undefined for anything else. */
export function securityEventTypeOf(error: unknown): SecurityEventType | undefined {
  return error instanceof AppError ? SECURITY_EVENT_BY_ERROR_CODE[error.code] : undefined;
}

/**
 * Stores the event. If that fails, the client still gets its 401 or 403, and the lost
 * entry is reported in the log instead.
 */
export async function recordSecurityEvent(
  recorder: SecurityEventRecorder,
  logger: Logger,
  event: SecurityEvent,
): Promise<void> {
  try {
    await recorder.record(event);
  } catch (recordError) {
    logger.error('Security event could not be recorded', {
      err: recordError,
      eventType: event.type,
    });
  }
}

function toSecurityEvent(error: unknown, request: Request): SecurityEvent | undefined {
  const type = securityEventTypeOf(error);
  if (type === undefined) {
    return undefined;
  }
  return {
    type,
    userId: findSignedInUser(request)?.id,
    // The path only: no query string, body or headers (SEC-8).
    endpoint: `${request.method} ${request.path}`,
  };
}

/**
 * Error middleware placed just before the error handler. It records every 401 and 403 in
 * the security log exactly once, wherever it was thrown: the auth guards or a service's
 * ownership check (SED-1, SED-2, SED-3). Then it passes the error on unchanged.
 */
export function createSecurityEventHandler(
  recorder: SecurityEventRecorder,
  logger: Logger,
): ErrorRequestHandler {
  return async (error: unknown, request, _response, next) => {
    const event = toSecurityEvent(error, request);
    if (event !== undefined) {
      await recordSecurityEvent(recorder, logger, event);
    }
    next(error);
  };
}
