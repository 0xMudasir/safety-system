import express, { type Express, type Router } from 'express';
import helmet from 'helmet';
import { API_BASE_PATH } from './config/constants.ts';
import { createErrorHandler } from './core/http/error-handler.ts';
import { notFoundHandler } from './core/http/not-found-handler.ts';
import type { Logger } from './core/logging/logger.ts';

export interface AppDependencies {
  readonly logger: Logger;
  /** Feature-module routers, mounted under the API base path. */
  readonly apiRouters: readonly [Router, ...Router[]];
}

/**
 * Builds the Express application. It reads no configuration and opens no connections,
 * so tests can build it with fakes.
 */
export function buildApp({ logger, apiRouters }: AppDependencies): Express {
  const app = express();

  app.use(helmet());
  // TODO(B11): allow the admin dashboard origin with cors (DECISIONS A2.5).
  app.use(express.json());

  app.use(API_BASE_PATH, ...apiRouters);

  app.use(notFoundHandler);
  app.use(createErrorHandler(logger));

  return app;
}
