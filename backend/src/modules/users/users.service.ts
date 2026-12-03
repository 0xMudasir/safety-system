import type { AccountStanding } from '../../core/auth/authentication.ts';
import { AccountStatus } from './users.model.ts';
import type { UsersRepository } from './users.repository.ts';

/** Business rules for user accounts (SRS 4.4 User). */
export class UsersService implements AccountStanding {
  private readonly repository: UsersRepository;

  constructor(repository: UsersRepository) {
    this.repository = repository;
  }

  /**
   * A suspended account is refused on every user endpoint (API-28). A user who has not
   * registered a profile yet is not suspended: API-03 is how they register.
   */
  async isSuspended(userId: string): Promise<boolean> {
    return (await this.repository.findAccountStatus(userId)) === AccountStatus.SUSPENDED;
  }
}
