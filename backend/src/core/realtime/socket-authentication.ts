import type { ExtendedError } from 'socket.io';
import { z } from 'zod';
import { SOCKET_CONNECT_EVENT } from '../../config/constants.ts';
import type { TokenVerifier } from '../../integrations/auth/token-verifier.ts';
import { assertUserMayUseApi, verifyToken, type AccountStanding } from '../auth/authentication.ts';
import { AppError } from '../errors/app-error.ts';
import { ErrorCode } from '../errors/error-code.ts';
import { ErrorMessage } from '../errors/error-message.ts';
import type { AppSocket } from './app-socket.ts';
import {
  reportSocketError,
  type SocketErrorBody,
  type SocketEventDependencies,
} from './socket-events.ts';

/** The client sends its sign-in token when it connects: `io(url, { auth: { token } })`. */
const handshakeAuth = z.object({ token: z.string().min(1) });

export interface SocketAuthenticationDependencies extends SocketEventDependencies {
  readonly tokenVerifier: TokenVerifier;
  readonly accountStanding: AccountStanding;
}

export type SocketMiddleware = (socket: AppSocket, next: (error?: ExtendedError) => void) => void;

/** The refusal the client receives in connect_error: `error.message` and `error.data.code`. */
function toConnectError(body: SocketErrorBody): ExtendedError {
  const error: ExtendedError = new Error(body.message);
  error.data = body;
  return error;
}

/**
 * Accepts a connection only with a valid user token, as requireUser does for REST: 401
 * for a missing or refused token or an unverified email, 403 for a suspended account.
 * Each refusal is recorded in the security log as "SOCKET connect" (SEC-1, SEC-8).
 */
export function createSocketAuthentication(
  dependencies: SocketAuthenticationDependencies,
): SocketMiddleware {
  const authenticate = async (socket: AppSocket): Promise<ExtendedError | undefined> => {
    let userId: string | undefined;
    try {
      const auth = handshakeAuth.safeParse(socket.handshake.auth);
      if (!auth.success) {
        throw new AppError(ErrorCode.UNAUTHENTICATED, ErrorMessage.INVALID_TOKEN);
      }
      const token = await verifyToken(dependencies.tokenVerifier, auth.data.token);
      userId = token.userId;
      await assertUserMayUseApi(token, dependencies.accountStanding);
      socket.data.userId = token.userId;
      return undefined;
    } catch (error) {
      return toConnectError(
        await reportSocketError(error, userId, SOCKET_CONNECT_EVENT, dependencies),
      );
    }
  };
  return (socket, next) => {
    void authenticate(socket).then(next);
  };
}
