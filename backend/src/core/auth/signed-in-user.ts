import type { Request } from 'express';

/** The account behind a request's verified sign-in token. */
export interface SignedInUser {
  /** The Firebase UID, which is also users.id. */
  readonly id: string;
  /** From the token, not the request body, so a client cannot claim another address. */
  readonly email: string;
}

const signedInUsers = new WeakMap<Request, SignedInUser>();

/** Called by requireUser and requireAdmin once the token is verified. */
export function rememberSignedInUser(request: Request, user: SignedInUser): void {
  signedInUsers.set(request, user);
}

/** The signed-in account, or undefined when the token was missing or refused. */
export function findSignedInUser(request: Request): SignedInUser | undefined {
  return signedInUsers.get(request);
}

/** For controllers, which only ever run behind requireUser or requireAdmin. */
export function getSignedInUser(request: Request): SignedInUser {
  const user = findSignedInUser(request);
  if (user === undefined) {
    throw new Error('getSignedInUser was called on a route without requireUser or requireAdmin');
  }
  return user;
}
