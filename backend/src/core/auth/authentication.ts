import type { Request, RequestHandler } from 'express';
import { BEARER_AUTHORIZATION_SCHEME } from '../../config/constants.ts';
import {
  InvalidTokenError,
  type TokenVerifier,
  type VerifiedToken,
} from '../../integrations/auth/token-verifier.ts';
import { AppError } from '../errors/app-error.ts';
import { ErrorCode } from '../errors/error-code.ts';
import { ErrorMessage } from '../errors/error-message.ts';
import { rememberSignedInUser } from './signed-in-user.ts';

/** Tells requireUser whether an account may use the API. The users module implements it. */
export interface AccountStanding {
  /** True for a suspended account (API-28). An account not registered yet is not suspended. */
  isSuspended(userId: string): Promise<boolean>;
}

export interface AuthenticationDependencies {
  readonly tokenVerifier: TokenVerifier;
  readonly accountStanding: AccountStanding;
}

/** The two guards the app puts in front of every protected route (SRS 4.6). */
export interface Authentication {
  /** User token: API-02 to API-26. */
  readonly requireUser: RequestHandler;
  /** Admin token with a verified email address: API-27 to API-35. */
  readonly requireAdmin: RequestHandler;
}

function unauthenticated(message: string, cause?: unknown): AppError {
  return new AppError(ErrorCode.UNAUTHENTICATED, message, { cause });
}

/** The token from `Authorization: Bearer <token>`; anything else is a missing token. */
function readBearerToken(request: Request): string {
  const [scheme, token, ...rest] = (request.headers.authorization ?? '').trim().split(/\s+/);
  if (scheme?.toLowerCase() !== BEARER_AUTHORIZATION_SCHEME || !token || rest.length > 0) {
    throw unauthenticated(ErrorMessage.INVALID_TOKEN);
  }
  return token;
}

/** Verifies a sign-in token. An invalid or expired token is a 401 (SED-1). */
export async function verifyToken(
  tokenVerifier: TokenVerifier,
  token: string,
): Promise<VerifiedToken> {
  try {
    return await tokenVerifier.verify(token);
  } catch (error) {
    if (error instanceof InvalidTokenError) {
      throw unauthenticated(ErrorMessage.INVALID_TOKEN, error);
    }
    throw error;
  }
}

/**
 * A user token may use the API (REST and voice signaling) only once the email is verified
 * (401, FR-53, UC-01) and while the account is not suspended (403, API-28).
 */
export async function assertUserMayUseApi(
  token: VerifiedToken,
  accountStanding: AccountStanding,
): Promise<void> {
  if (!token.emailVerified) {
    throw unauthenticated(ErrorMessage.EMAIL_NOT_VERIFIED);
  }
  if (await accountStanding.isSuspended(token.userId)) {
    throw new AppError(ErrorCode.FORBIDDEN, ErrorMessage.ACCOUNT_SUSPENDED);
  }
}

/**
 * Verifies the request's token and remembers its account for the controllers and the
 * security log. A missing, invalid or expired token is a 401 (SED-1).
 */
async function verifyRequestToken(
  tokenVerifier: TokenVerifier,
  request: Request,
): Promise<VerifiedToken> {
  const token = await verifyToken(tokenVerifier, readBearerToken(request));
  rememberSignedInUser(request, { id: token.userId, email: token.email });
  return token;
}

/**
 * Builds the guards. Every rejection is an AppError (401 or 403), which the security
 * event handler records once in the security log (SEC-8).
 */
export function createAuthentication({
  tokenVerifier,
  accountStanding,
}: AuthenticationDependencies): Authentication {
  const requireUser: RequestHandler = async (request, _response, next) => {
    const token = await verifyRequestToken(tokenVerifier, request);
    await assertUserMayUseApi(token, accountStanding);
    next();
  };

  const requireAdmin: RequestHandler = async (request, _response, next) => {
    const token = await verifyRequestToken(tokenVerifier, request);
    if (!token.emailVerified) {
      throw unauthenticated(ErrorMessage.EMAIL_NOT_VERIFIED);
    }
    if (!token.isAdmin) {
      // SED-3: a non-admin calls an admin route.
      throw new AppError(ErrorCode.FORBIDDEN, ErrorMessage.ADMIN_ROLE_REQUIRED);
    }
    next();
  };

  return { requireUser, requireAdmin };
}
