import { loadConfig } from '../config/config.ts';
import { createLogger, LogLevel } from '../core/logging/logger.ts';
import { MigrationDirection, runMigrations } from './migrations.ts';

/**
 * Command line for migrations:
 *   npm run migrate        applies every pending migration
 *   npm run migrate:down   reverts the latest migration
 */
async function migrate(directionArgument: string | undefined): Promise<void> {
  const direction = Object.values(MigrationDirection).find((value) => value === directionArgument);
  if (direction === undefined) {
    throw new Error('Pass the direction: "up" or "down"');
  }
  const config = loadConfig(process.env);
  const logger = createLogger(config.logLevel);
  const migrations = await runMigrations({ databaseUrl: config.databaseUrl, direction, logger });
  logger.info('Migrations finished', { direction, count: migrations.length });
}

try {
  await migrate(process.argv[2]);
} catch (error) {
  createLogger(LogLevel.ERROR).error('Migrations failed', { err: error });
  process.exitCode = 1;
}
