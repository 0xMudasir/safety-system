import { z } from 'zod';
import type { QueryRunner } from '../../db/query-runner.ts';
import { sql } from '../../db/sql.ts';
import { AccountStatus } from './users.model.ts';

const accountStatusRow = z.object({ account_status: z.enum(AccountStatus) });

/** SQL for the users table (SRS 4.4 User). */
export class UsersRepository {
  private readonly database: QueryRunner;

  constructor(database: QueryRunner) {
    this.database = database;
  }

  /** The account's status, or undefined when the user has not registered a profile yet. */
  async findAccountStatus(userId: string): Promise<AccountStatus | undefined> {
    const row = await this.database.one(
      sql`SELECT account_status FROM users WHERE id = ${userId}`,
      accountStatusRow,
    );
    return row?.account_status;
  }
}
