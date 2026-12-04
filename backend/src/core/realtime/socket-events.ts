import type { z } from 'zod';
import { SOCKET_ENDPOINT_PREFIX } from '../../config/constants.ts';
import type { SecurityEventRecorder } from '../auth/security-event.ts';
import { recordSecurityEvent, securityEventTypeOf } from '../auth/security-event-handler.ts';
import { AppError } from '../errors/app-error.ts';
import { ErrorCode } from '../errors/error-code.ts';
import { ErrorMessage } from '../errors/error-message.ts';
import { describeInvalidFields } from '../http/validate-request.ts';
import type { Logger } from '../logging/logger.ts';
import type { AppSocket } from './app-socket.ts';

/** The error of a refused socket event, as in REST error bodies (SRS 5.3). */
export interface SocketErrorBody {
  readonly code: ErrorCode;
  readonly message: string;
}

/** The acknowledgement a client receives for each event it sends. */
export type SocketAck =
  | ({ readonly ok: true } & Readonly<Record<string, unknown>>)
  | { readonly ok: false; readonly error: SocketErrorBody };

export interface SocketEventDependencies {
  readonly securityEventRecorder: SecurityEventRecorder;
  readonly logger: Logger;
}

/**
 * Turns an error into the body the client receives. A 401 or 403 is recorded once in the
 * security log (SEC-8); an unexpected error is logged and hidden behind INTERNAL_ERROR.
 */
export async function reportSocketError(
  error: unknown,
  userId: string | undefined,
  event: string,
  { securityEventRecorder, logger }: SocketEventDependencies,
): Promise<SocketErrorBody> {
  const type = securityEventTypeOf(error);
  if (type !== undefined) {
    await recordSecurityEvent(securityEventRecorder, logger, {
      type,
      userId,
      endpoint: `${SOCKET_ENDPOINT_PREFIX} ${event}`,
    });
  }
  if (error instanceof AppError) {
    return { code: error.code, message: error.message };
  }
  logger.error('Socket event failed', { err: error, event });
  return { code: ErrorCode.INTERNAL_ERROR, message: ErrorMessage.INTERNAL_ERROR };
}

/**
 * Registers a handler for one client event, as validateRequest does for a route: the
 * payload is checked against the schema first (400 VALIDATION_FAILED), and the client's
 * acknowledgement gets `{ ok: true, ...result }` or `{ ok: false, error }`. A handler
 * error never reaches Socket.IO, so one bad event can't break the connection.
 */
export function handleSocketEvent<Schema extends z.ZodType>(
  socket: AppSocket,
  event: string,
  schema: Schema,
  handler: (payload: z.output<Schema>) => object | Promise<object>,
  dependencies: SocketEventDependencies,
): void {
  const run = async (payload: unknown): Promise<SocketAck> => {
    try {
      const result = schema.safeParse(payload);
      if (!result.success) {
        throw new AppError(ErrorCode.VALIDATION_FAILED, describeInvalidFields(result.error));
      }
      return { ok: true, ...(await handler(result.data)) };
    } catch (error) {
      return {
        ok: false,
        error: await reportSocketError(error, socket.data.userId, event, dependencies),
      };
    }
  };
  socket.on(event, (payload: unknown, acknowledge: unknown) => {
    void run(payload).then((ack) => {
      if (typeof acknowledge === 'function') {
        (acknowledge as (response: SocketAck) => void)(ack);
      }
    });
  });
}
