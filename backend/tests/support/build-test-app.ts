import type { Express, Router } from 'express';
import { buildApp } from '../../src/app.ts';
import { createAuthentication, type AccountStanding } from '../../src/core/auth/authentication.ts';
import type { SecurityEventRecorder } from '../../src/core/auth/security-event.ts';
import type { FailedSyncRecorder } from '../../src/core/http/failed-sync-counter.ts';
import { HealthController } from '../../src/modules/health/health.controller.ts';
import { createHealthRouter } from '../../src/modules/health/health.routes.ts';
import { HealthService } from '../../src/modules/health/health.service.ts';
import { FakeAccountStanding } from './auth/fake-account-standing.ts';
import { FakeTokenVerifier } from './auth/fake-token-verifier.ts';
import { RecordingSecurityEventRecorder } from './auth/recording-security-event-recorder.ts';
import { FixedClock } from './fixed-clock.ts';
import { RecordingFailedSyncRecorder } from './recording-failed-sync-recorder.ts';
import { RecordingLogger } from './recording-logger.ts';

/** The admin dashboard origin the test app allows (CORS). */
export const TEST_ADMIN_DASHBOARD_ORIGIN = 'https://admin.example.com';

export interface TestAppOptions {
  /** Extra routers next to the real public ones, for example one that throws. */
  readonly publicRouters?: readonly Router[];
  readonly userRouters?: readonly Router[];
  readonly adminRouters?: readonly Router[];
  /** Replace the fakes, for example with the real services in database tests. */
  readonly accountStanding?: AccountStanding;
  readonly securityEventRecorder?: SecurityEventRecorder;
  readonly failedSyncRecorder?: FailedSyncRecorder;
}

export interface TestApp {
  readonly app: Express;
  readonly logger: RecordingLogger;
  readonly tokenVerifier: FakeTokenVerifier;
  readonly accountStanding: FakeAccountStanding;
  /** Used unless the test passed its own securityEventRecorder. */
  readonly securityEvents: RecordingSecurityEventRecorder;
  /** Used unless the test passed its own failedSyncRecorder. */
  readonly failedSyncs: RecordingFailedSyncRecorder;
}

/**
 * Builds the real application with fakes for Firebase, the account check and the
 * security log, and a recording logger.
 */
export function buildTestApp(options: TestAppOptions = {}): TestApp {
  const logger = new RecordingLogger();
  const tokenVerifier = new FakeTokenVerifier();
  const accountStanding = new FakeAccountStanding();
  const securityEvents = new RecordingSecurityEventRecorder();
  const failedSyncs = new RecordingFailedSyncRecorder();
  const healthService = new HealthService({
    probes: [],
    clock: new FixedClock(new Date()),
    logger,
  });
  const healthRouter = createHealthRouter(new HealthController(healthService));

  const app = buildApp({
    logger,
    authentication: createAuthentication({
      tokenVerifier,
      accountStanding: options.accountStanding ?? accountStanding,
    }),
    securityEventRecorder: options.securityEventRecorder ?? securityEvents,
    failedSyncRecorder: options.failedSyncRecorder ?? failedSyncs,
    adminDashboardOrigin: TEST_ADMIN_DASHBOARD_ORIGIN,
    publicRouters: [healthRouter, ...(options.publicRouters ?? [])],
    userRouters: options.userRouters ?? [],
    adminRouters: options.adminRouters ?? [],
  });
  return { app, logger, tokenVerifier, accountStanding, securityEvents, failedSyncs };
}
