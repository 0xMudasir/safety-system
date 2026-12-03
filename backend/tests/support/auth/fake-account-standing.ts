import type { AccountStanding } from '../../../src/core/auth/authentication.ts';

/** An AccountStanding fake: every account is active until a test suspends it. */
export class FakeAccountStanding implements AccountStanding {
  private readonly suspendedUserIds = new Set<string>();

  suspend(userId: string): void {
    this.suspendedUserIds.add(userId);
  }

  isSuspended(userId: string): Promise<boolean> {
    return Promise.resolve(this.suspendedUserIds.has(userId));
  }
}
