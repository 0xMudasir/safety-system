import { z } from 'zod';
import type { QueryRunner } from '../../db/query-runner.ts';
import { sql } from '../../db/sql.ts';
import { HealthComponent, type HealthProbe } from './health-probe.ts';

/** The database is up when it answers a query. */
export class DatabaseProbe implements HealthProbe {
  readonly component = HealthComponent.DATABASE;
  private readonly database: QueryRunner;

  constructor(database: QueryRunner) {
    this.database = database;
  }

  async check(): Promise<void> {
    await this.database.one(sql`SELECT 1 AS answer`, z.object({ answer: z.literal(1) }));
  }
}
