import type { RequestHandler } from 'express';
import { AppError } from '../errors/app-error.ts';
import { ErrorCode } from '../errors/error-code.ts';
import { ErrorMessage } from '../errors/error-message.ts';

/** Mounted after every router: a request that matched no route gets 404 NOT_FOUND. */
export const notFoundHandler: RequestHandler = () => {
  throw new AppError(ErrorCode.NOT_FOUND, ErrorMessage.ROUTE_NOT_FOUND);
};
