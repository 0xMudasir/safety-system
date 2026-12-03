import { AppError } from '../errors/app-error.ts';
import { ErrorCode } from '../errors/error-code.ts';
import { ErrorMessage } from '../errors/error-message.ts';

/*
 * Ownership checks for the services (SEC-2, SED-2, BR-11): a user reads and changes only
 * their own records. A refusal is a 403 FORBIDDEN, which the security event handler logs
 * as unauthorized_request. Incidents shared through IncidentShare are checked by the
 * incidents service itself.
 */

/** For a record that exists: it must belong to the signed-in user. */
export function assertOwnedBy(ownerId: string, signedInUserId: string): void {
  if (ownerId !== signedInUserId) {
    throw new AppError(ErrorCode.FORBIDDEN, ErrorMessage.NOT_OWN_RECORD);
  }
}

/**
 * For sync with IDs generated on the phone (PUT, BR-13): a new ID (no owner yet) creates
 * the record; an existing ID must belong to the signed-in user.
 */
export function assertNewOrOwnedBy(ownerId: string | undefined, signedInUserId: string): void {
  if (ownerId !== undefined) {
    assertOwnedBy(ownerId, signedInUserId);
  }
}

/**
 * For a record that another record points to (a risk event to its journey, an alert to its
 * incident): it must already be on the server (400 with the given message, since the phone
 * syncs it first) and belong to the signed-in user (403).
 */
export function assertSyncedAndOwnedBy(
  ownerId: string | undefined,
  signedInUserId: string,
  notSyncedMessage: string,
): void {
  if (ownerId === undefined) {
    throw new AppError(ErrorCode.VALIDATION_FAILED, notSyncedMessage);
  }
  assertOwnedBy(ownerId, signedInUserId);
}
