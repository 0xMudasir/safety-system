import { Router } from 'express';
import request from 'supertest';
import { describe, expect, it } from 'vitest';
import { assertOwnedBy } from '../../../src/core/auth/ownership.ts';
import type { SecurityEventRecorder } from '../../../src/core/auth/security-event.ts';
import { getSignedInUser } from '../../../src/core/auth/signed-in-user.ts';
import { AppError } from '../../../src/core/errors/app-error.ts';
import { ErrorCode } from '../../../src/core/errors/error-code.ts';
import { TEST_USER, TestToken } from '../../support/auth/fake-token-verifier.ts';
import { buildTestApp } from '../../support/build-test-app.ts';

const OTHER_USER_ID = 'firebase-uid-other-user';

/** Stands in for a service that loads another user's record. */
function recordsRouter(): Router {
  const router = Router();
  router.get('/test/records/:ownerId', (request, response) => {
    assertOwnedBy(request.params.ownerId, getSignedInUser(request).id);
    response.json({ ok: true });
  });
  router.get('/test/app-error/:code', (request) => {
    throw new AppError(request.params.code as ErrorCode, 'Rejected by the test route.');
  });
  return router;
}

const AUTHORIZATION = `Bearer ${TestToken.USER}`;

describe('Security event handler (SEC-8)', () => {
  it("SED-2 logs one unauthorized_request event when a service refuses another user's record (403)", async () => {
    const { app, securityEvents } = buildTestApp({ userRouters: [recordsRouter()] });

    const response = await request(app)
      .get(`/api/v1/test/records/${OTHER_USER_ID}`)
      .set('Authorization', AUTHORIZATION);

    expect(response.status).toBe(403);
    expect(response.body).toEqual({
      error: { code: 'FORBIDDEN', message: 'This record belongs to another account.' },
    });
    expect(securityEvents.events).toEqual([
      {
        type: 'unauthorized_request',
        userId: TEST_USER.userId,
        endpoint: `GET /api/v1/test/records/${OTHER_USER_ID}`,
      },
    ]);
  });

  it('SED-2 logs nothing when the record is the user’s own', async () => {
    const { app, securityEvents } = buildTestApp({ userRouters: [recordsRouter()] });

    const response = await request(app)
      .get(`/api/v1/test/records/${TEST_USER.userId}`)
      .set('Authorization', AUTHORIZATION);

    expect(response.status).toBe(200);
    expect(securityEvents.events).toEqual([]);
  });

  it.each([ErrorCode.VALIDATION_FAILED, ErrorCode.NOT_FOUND, ErrorCode.CONFLICT])(
    'SEC-8 logs no security event for %s, which is not a security failure',
    async (code) => {
      const { app, securityEvents } = buildTestApp({ userRouters: [recordsRouter()] });

      await request(app).get(`/api/v1/test/app-error/${code}`).set('Authorization', AUTHORIZATION);

      expect(securityEvents.events).toEqual([]);
    },
  );

  it('SEC-8 still answers 401 when the security log cannot be written, and reports it at ERROR', async () => {
    const brokenRecorder: SecurityEventRecorder = {
      record: () => Promise.reject(new Error('security_logs is unavailable')),
    };
    const { app, logger } = buildTestApp({
      userRouters: [recordsRouter()],
      securityEventRecorder: brokenRecorder,
    });

    const response = await request(app).get(`/api/v1/test/records/${OTHER_USER_ID}`);

    expect(response.status).toBe(401);
    const errors = logger.entriesAt('error');
    expect(errors).toHaveLength(1);
    expect(errors[0]?.message).toBe('Security event could not be recorded');
    expect(errors[0]?.context.eventType).toBe('invalid_token');
  });
});
