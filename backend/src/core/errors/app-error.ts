import type { HttpStatus } from '../http/http-status.ts';
import { HTTP_STATUS_BY_ERROR_CODE, type ErrorCode } from './error-code.ts';

/**
 * An error the API reports to the client. The central error handler turns it into
 * `{ "error": { "code", "message" } }` with the HTTP status of its code (SRS 5.3).
 */
export class AppError extends Error {
  override readonly name = 'AppError';
  readonly code: ErrorCode;
  readonly httpStatus: HttpStatus;

  constructor(code: ErrorCode, message: string, options?: ErrorOptions) {
    super(message, options);
    this.code = code;
    this.httpStatus = HTTP_STATUS_BY_ERROR_CODE[code];
  }
}
