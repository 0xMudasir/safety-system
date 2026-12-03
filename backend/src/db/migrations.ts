import { fileURLToPath } from 'node:url';
import { runner } from 'node-pg-migrate';
import type { Logger } from '../core/logging/logger.ts';

/** Plain SQL migration files, each with an "Up Migration" and a "Down Migration" part (A2.2). */
const MIGRATIONS_DIRECTORY = fileURLToPath(new URL('../../migrations/', import.meta.url));

/** Table in which node-pg-migrate records the migrations already run. */
const MIGRATIONS_TABLE = 'pgmigrations';

export const MigrationDirection = {
  UP: 'up',
  DOWN: 'down',
} as const;
export type MigrationDirection = (typeof MigrationDirection)[keyof typeof MigrationDirection];

/** Pass as `count` to run every pending migration (up) or revert every applied one (down). */
export const ALL_MIGRATIONS = Number.POSITIVE_INFINITY;

export interface MigrationRun {
  readonly databaseUrl: string;
  readonly direction: MigrationDirection;
  readonly logger: Logger;
  /** How many migrations to run. Default: all of them up, or the latest one down. */
  readonly count?: number;
}

/**
 * Applies or reverts migrations in one transaction, so a failing migration leaves the
 * database unchanged. Returns the names of the migrations that ran.
 */
export async function runMigrations({
  databaseUrl,
  direction,
  logger,
  count = direction === MigrationDirection.UP ? ALL_MIGRATIONS : 1,
}: MigrationRun): Promise<string[]> {
  const migrations = await runner({
    databaseUrl,
    dir: MIGRATIONS_DIRECTORY,
    migrationsTable: MIGRATIONS_TABLE,
    direction,
    count,
    checkOrder: true,
    singleTransaction: true,
    logger: {
      info: (message) => {
        logger.info(message);
      },
      warn: (message) => {
        logger.warn(message);
      },
      error: (message) => {
        logger.error(message);
      },
    },
  });
  return migrations.map((migration) => migration.name);
}
