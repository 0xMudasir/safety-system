/** The sign-in accounts of the identity provider (Firebase Authentication, ADR-6). */
export interface SignInAccounts {
  /**
   * Whether the sign-in account still exists. A token stays valid for up to an hour after
   * its account is deleted, so registration (API-03) asks first.
   */
  exists(userId: string): Promise<boolean>;

  /**
   * Deletes the sign-in account (API-29). An account that no longer exists counts as
   * deleted, so a retried deletion succeeds.
   */
  delete(userId: string): Promise<void>;
}
