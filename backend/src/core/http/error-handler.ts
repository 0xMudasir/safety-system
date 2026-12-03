import type { ErrorRequestHandler } from 'express';
import { AppError } from '../errors/app-error.ts';
import { ErrorCode } from '../errors/error-code.ts';
import { ErrorMessage } from '../errors/error-message.ts';
import type { Logger } from '../logging/logger.ts';
import { HttpStatus } from './http-status.ts';

/** The error body of every failed request (SRS 5.3). */
export interface ErrorResponseBody {
  readonly error: {
    readonly code: ErrorCode;
    readonly message: string;
  };
}

/**
 * True for errors Express or its body parser raise for a malformed request, such as
 * invalid JSON. They carry a 4xx `status`.
 */
function isMalformedRequestError(error: unknown): boolean {
  return (
    error instanceof Error &&
    'status' in error &&
    typeof error.status === 'number' &&
    error.status >= HttpStatus.BAD_REQUEST &&
    error.status < HttpStatus.INTERNAL_SERVER_ERROR
  );
}

function toAppError(error: unknown): AppError {
  if (error instanceof AppError) {
    return error;
  }
  if (isMalformedRequestError(error)) {
    return new AppError(ErrorCode.VALIDATION_FAILED, ErrorMessage.UNREADABLE_REQUEST, {
      cause: error,
    });
  }
  return new AppError(ErrorCode.INTERNAL_ERROR, ErrorMessage.INTERNAL_ERROR, { cause: error });
}

/**
 * The single place where errors become HTTP responses. Rejected requests are logged at
 * WARN without their contents (SED-8); unexpected errors at ERROR, while the client gets
 * only the INTERNAL_ERROR code and a generic message, never a stack trace (SED-15).
 */
export function createErrorHandler(logger: Logger): ErrorRequestHandler {
  return (error: unknown, request, response, next) => {
    if (response.headersSent) {
      next(error);
      return;
    }

    const appError = toAppError(error);
    const requestSummary = { method: request.method, path: request.path };
    if (appError.httpStatus >= HttpStatus.INTERNAL_SERVER_ERROR) {
      logger.error('Request failed with an unexpected error', { ...requestSummary, err: error });
    } else {
      logger.warn('Request rejected', { ...requestSummary, code: appError.code });
    }

    const body: ErrorResponseBody = {
      error: { code: appError.code, message: appError.message },
    };
    response.status(appError.httpStatus).json(body);
  };
}
