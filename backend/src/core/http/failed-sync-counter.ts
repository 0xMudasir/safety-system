import type { RequestHandler } from 'express';
import type { Logger } from '../logging/logger.ts';
import { HttpStatus } from './http-status.ts';

/** Stores that one sync request failed. The failed-sync-requests module implements it. */
export interface FailedSyncRecorder {
  recordFailure(): Promise<void>;
}

/** The app syncs its records with PUT, under IDs made on the phone (SRS 5.3, BR-13). */
const SYNC_METHOD = 'PUT';

/**
 * Counts the sync requests the backend answers with an error, 4xx or 5xx (API-31,
 * DECISIONS B-4 and D-020). It is mounted in front of the user endpoints, so every PUT
 * from the app is counted, including one refused for its token; admin requests are not.
 * The count is stored once the response is sent, so it never delays or changes it.
 */
export function createFailedSyncCounter(
  recorder: FailedSyncRecorder,
  logger: Logger,
): RequestHandler {
  return (request, response, next) => {
    if (request.method === SYNC_METHOD) {
      response.once('finish', () => {
        if (response.statusCode >= HttpStatus.BAD_REQUEST) {
          recorder.recordFailure().catch((error: unknown) => {
            logger.error('A failed sync request could not be counted', { err: error });
          });
        }
      });
    }
    next();
  };
}
