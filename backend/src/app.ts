import cors from 'cors';
import express, { type Express, type Router } from 'express';
import helmet from 'helmet';
import { API_BASE_PATH, ApiRoute } from './config/constants.ts';
import type { Authentication } from './core/auth/authentication.ts';
import type { SecurityEventRecorder } from './core/auth/security-event.ts';
import { createSecurityEventHandler } from './core/auth/security-event-handler.ts';
import { createErrorHandler } from './core/http/error-handler.ts';
import {
  createFailedSyncCounter,
  type FailedSyncRecorder,
} from './core/http/failed-sync-counter.ts';
import { notFoundHandler } from './core/http/not-found-handler.ts';
import type { Logger } from './core/logging/logger.ts';

export interface AppDependencies {
  readonly logger: Logger;
  readonly authentication: Authentication;
  readonly securityEventRecorder: SecurityEventRecorder;
  /** Counts failed sync requests for the admin statistics (API-31). */
  readonly failedSyncRecorder: FailedSyncRecorder;
  /** The only origin from which browsers may call the admin API (A2.5). */
  readonly adminDashboardOrigin: string;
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
  failedSyncRecorder,
  adminDashboardOrigin,
  publicRouters,
  userRouters,
  adminRouters,
}: AppDependencies): Express {
  const app = express();

  app.use(helmet());
  app.use(express.json());

  // Denied by default (SEC-1, SED-1, SED-3): apart from the public routers, every API path
  // needs a valid user token, and every admin path the admin claim, before any module
  // code runs. Unknown admin paths end here, so they never reach the user routers. Only
  // the admin dashboard is a browser app, so only the admin paths allow its origin (CORS).
  // Failed sync requests from the app are counted before the token check, so a refused
  // token counts too (API-31, DECISIONS D-020).
  app.use(API_BASE_PATH, ...publicRouters);
  app.use(
    `${API_BASE_PATH}${ApiRoute.ADMIN}`,
    cors({ origin: adminDashboardOrigin }),
    authentication.requireAdmin,
    ...adminRouters,
    notFoundHandler,
  );
  app.use(
    API_BASE_PATH,
    createFailedSyncCounter(failedSyncRecorder, logger),
    authentication.requireUser,
    ...userRouters,
  );

  app.use(notFoundHandler);
  app.use(createSecurityEventHandler(securityEventRecorder, logger));
  app.use(createErrorHandler(logger));

  return app;
}
