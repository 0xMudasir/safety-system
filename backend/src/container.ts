import type { Express } from 'express';
import { buildApp } from './app.ts';
import type { AppConfig } from './config/config.ts';
import { createLogger, type Logger } from './core/logging/logger.ts';
import { createDatabase, type Database } from './db/database.ts';
import { HealthController } from './modules/health/health.controller.ts';
import { createHealthRouter } from './modules/health/health.routes.ts';
import { HealthService } from './modules/health/health.service.ts';

export interface Container {
  readonly app: Express;
  readonly logger: Logger;
  readonly database: Database;
}

/**
 * The composition root: the only place that creates services and wires them together.
 * Modules receive what they need through their constructors.
 */
export function createContainer(config: AppConfig): Container {
  const logger = createLogger(config.logLevel);
  const database = createDatabase(config.databaseUrl, logger);

  const healthController = new HealthController(new HealthService());

  const app = buildApp({
    logger,
    apiRouters: [createHealthRouter(healthController)],
  });

  return { app, logger, database };
}
