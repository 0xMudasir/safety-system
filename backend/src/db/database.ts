import { Pool } from 'pg';
import type { z } from 'zod';
import type { Logger } from '../core/logging/logger.ts';
import { PgQueryRunner, type QueryRunner } from './query-runner.ts';
import { sql, type SqlQuery } from './sql.ts';

export interface Database extends QueryRunner {
  /**
   * Runs `work` in one transaction: every write commits together if it succeeds, and
   * all of them are rolled back if it throws (SRS 4.4 Consistency). The error is rethrown.
   */
  transaction<Result>(work: (transaction: QueryRunner) => Promise<Result>): Promise<Result>;

  /** Closes every connection; called when the server stops. */
  close(): Promise<void>;
}

/** The PostgreSQL database, through a pg connection pool. */
export class PostgresDatabase implements Database {
  private readonly pool: Pool;
  private readonly poolQueryRunner: PgQueryRunner;

  constructor(pool: Pool) {
    this.pool = pool;
    this.poolQueryRunner = new PgQueryRunner(pool);
  }

  many<RowSchema extends z.ZodType>(
    query: SqlQuery,
    rowSchema: RowSchema,
  ): Promise<z.output<RowSchema>[]> {
    return this.poolQueryRunner.many(query, rowSchema);
  }

  one<RowSchema extends z.ZodType>(
    query: SqlQuery,
    rowSchema: RowSchema,
  ): Promise<z.output<RowSchema> | undefined> {
    return this.poolQueryRunner.one(query, rowSchema);
  }

  execute(query: SqlQuery): Promise<number> {
    return this.poolQueryRunner.execute(query);
  }

  async transaction<Result>(work: (transaction: QueryRunner) => Promise<Result>): Promise<Result> {
    const client = await this.pool.connect();
    const transaction = new PgQueryRunner(client);
    let brokenConnectionError: Error | undefined;
    try {
      await transaction.execute(sql`BEGIN`);
      const result = await work(transaction);
      await transaction.execute(sql`COMMIT`);
      return result;
    } catch (error) {
      try {
        await transaction.execute(sql`ROLLBACK`);
      } catch (rollbackError) {
        // The connection is unusable: release() below destroys it instead of reusing it.
        brokenConnectionError =
          rollbackError instanceof Error ? rollbackError : new Error(String(rollbackError));
      }
      throw error;
    } finally {
      client.release(brokenConnectionError);
    }
  }

  close(): Promise<void> {
    return this.pool.end();
  }
}

/** Creates the database connection pool. Connections are opened on first use. */
export function createDatabase(databaseUrl: string, logger: Logger): Database {
  const pool = new Pool({ connectionString: databaseUrl });
  pool.on('error', (error) => {
    logger.error('An idle database connection failed', { err: error });
  });
  return new PostgresDatabase(pool);
}
