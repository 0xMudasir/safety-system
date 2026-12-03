import type { Express, Router } from 'express';
import { buildApp } from '../../src/app.ts';
import { HealthController } from '../../src/modules/health/health.controller.ts';
import { createHealthRouter } from '../../src/modules/health/health.routes.ts';
import { HealthService } from '../../src/modules/health/health.service.ts';
import { RecordingLogger } from './recording-logger.ts';

export interface TestApp {
  readonly app: Express;
  readonly logger: RecordingLogger;
}

/**
 * Builds the real application with a recording logger. Tests can mount extra routers
 * (for example, one that throws) next to the real module routers.
 */
export function buildTestApp(extraRouters: readonly Router[] = []): TestApp {
  const logger = new RecordingLogger();
  const healthRouter = createHealthRouter(new HealthController(new HealthService()));
  const app = buildApp({ logger, apiRouters: [healthRouter, ...extraRouters] });
  return { app, logger };
}
