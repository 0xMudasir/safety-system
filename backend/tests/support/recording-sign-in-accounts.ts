import type { SignInAccounts } from '../../src/integrations/auth/sign-in-accounts.ts';

/** A fake of Firebase Authentication: records the deleted accounts, or fails if told to. */
export class RecordingSignInAccounts implements SignInAccounts {
  readonly deletedUserIds: string[] = [];
  /** When set, every deletion fails with this error. */
  failure: Error | undefined;

  delete(userId: string): Promise<void> {
    if (this.failure !== undefined) {
      return Promise.reject(this.failure);
    }
    this.deletedUserIds.push(userId);
    return Promise.resolve();
  }
}
