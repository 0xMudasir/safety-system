import express, { type Express, type Router } from 'express';
import helmet from 'helmet';
import { API_BASE_PATH, ApiRoute } from './config/constants.ts';
import type { Authentication } from './core/auth/authentication.ts';
import type { SecurityEventRecorder } from './core/auth/security-event.ts';
import { createSecurityEventHandler } from './core/auth/security-event-handler.ts';
import { createErrorHandler } from './core/http/error-handler.ts';
import { notFoundHandler } from './core/http/not-found-handler.ts';
import type { Logger } from './core/logging/logger.ts';

export interface AppDependencies {
  readonly logger: Logger;
  readonly authentication: Authentication;
  readonly securityEventRecorder: SecurityEventRecorder;
  /** Routers that need no sign-in token: only API-01. */
  readonly publicRouters: readonly [Router, ...Router[]];
  /** Routers for signed-in users (API-02 to API-26), mounted under the API base path. */
  readonly userRouters: readonly Router[];
  /** Routers for admins (API-27 to API-35), mounted under /admin. */
  readonly adminRouters: readonly Router[];
}

/**
 * Builds the Express application. It reads no configuration and opens no connections,
 * so tests can build it with fakes.
 */
export function buildApp({
  logger,
  authentication,
  securityEventRecorder,
  publicRouters,
  userRouters,
  adminRouters,
}: AppDependencies): Express {
  const app = express();

  app.use(helmet());
  // TODO(B11): allow the admin dashboard origin with cors (DECISIONS A2.5).
  app.use(express.json());

  // Denied by default (SEC-1, SED-1, SED-3): apart from the public routers, every API path
  // needs a valid user token, and every admin path the admin claim, before any module
  // code runs. Unknown admin paths end here, so they never reach the user routers.
  app.use(API_BASE_PATH, ...publicRouters);
  app.use(
    `${API_BASE_PATH}${ApiRoute.ADMIN}`,
    authentication.requireAdmin,
    ...adminRouters,
    notFoundHandler,
  );
  app.use(API_BASE_PATH, authentication.requireUser, ...userRouters);

  app.use(notFoundHandler);
  app.use(createSecurityEventHandler(securityEventRecorder, logger));
  app.use(createErrorHandler(logger));

  return app;
}
