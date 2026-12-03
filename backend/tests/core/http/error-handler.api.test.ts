import { Router } from 'express';
import request from 'supertest';
import { describe, expect, it } from 'vitest';
import { AppError } from '../../../src/core/errors/app-error.ts';
import { ErrorCode } from '../../../src/core/errors/error-code.ts';
import { buildTestApp } from '../../support/build-test-app.ts';

const INTERNAL_DETAIL = 'database password rejected at db.internal:5432';

function failingRouter(): Router {
  const router = Router();
  router.get('/test/throws', () => {
    throw new Error(INTERNAL_DETAIL);
  });
  router.get('/test/rejects', async () => {
    await Promise.resolve();
    throw new Error(INTERNAL_DETAIL);
  });
  router.get('/test/app-error/:code', (request) => {
    throw new AppError(request.params.code as ErrorCode, 'Rejected by the test route.');
  });
  router.post('/test/echo', (request, response) => {
    response.json(request.body);
  });
  return router;
}

describe('Central error handling (SRS 5.3 error body)', () => {
  it('SRS 5.3 returns 404 NOT_FOUND in the standard error body for an unknown route', async () => {
    const { app, logger } = buildTestApp();

    const response = await request(app).get('/no-such-route');

    expect(response.status).toBe(404);
    expect(response.body).toEqual({
      error: { code: 'NOT_FOUND', message: expect.any(String) as string },
    });
    expect(logger.entriesAt('warn')).toHaveLength(1);
  });

  it.each([
    ['VALIDATION_FAILED', 400],
    ['UNAUTHENTICATED', 401],
    ['FORBIDDEN', 403],
    ['NOT_FOUND', 404],
    ['CONFLICT', 409],
    ['INTERNAL_ERROR', 500],
  ])('SRS 5.3 sends %s with HTTP %i', async (code, status) => {
    const { app } = buildTestApp({ publicRouters: [failingRouter()] });

    const response = await request(app).get(`/api/v1/test/app-error/${code}`);

    expect(response.status).toBe(status);
    expect(response.body).toEqual({
      error: { code, message: 'Rejected by the test route.' },
    });
  });

  it.each(['/api/v1/test/throws', '/api/v1/test/rejects'])(
    'SED-15 answers an unexpected error from %s with 500 INTERNAL_ERROR and no internal details',
    async (path) => {
      const { app, logger } = buildTestApp({ publicRouters: [failingRouter()] });

      const response = await request(app).get(path);

      expect(response.status).toBe(500);
      expect(response.body).toEqual({
        error: { code: 'INTERNAL_ERROR', message: expect.any(String) as string },
      });
      expect(response.text).not.toContain(INTERNAL_DETAIL);
      expect(response.text).not.toMatch(/\bat .+:\d+:\d+/);
      const errors = logger.entriesAt('error');
      expect(errors).toHaveLength(1);
      expect(errors[0]?.context.err).toBeInstanceOf(Error);
    },
  );

  it('SED-8 rejects a body that is not valid JSON with 400 VALIDATION_FAILED and logs no contents', async () => {
    const { app, logger } = buildTestApp({ publicRouters: [failingRouter()] });
    const malformedBody = '{"incidentText": "secret detail"';

    const response = await request(app)
      .post('/api/v1/test/echo')
      .set('Content-Type', 'application/json')
      .send(malformedBody);

    expect(response.status).toBe(400);
    expect(response.body).toEqual({
      error: { code: 'VALIDATION_FAILED', message: expect.any(String) as string },
    });
    const warnings = logger.entriesAt('warn');
    expect(warnings).toHaveLength(1);
    expect(JSON.stringify(warnings)).not.toContain('secret detail');
  });

  it('SED-5 sends security headers and hides the server framework', async () => {
    const { app } = buildTestApp();

    const response = await request(app).get('/api/v1/health');

    expect(response.headers['strict-transport-security']).toBeDefined();
    expect(response.headers['x-content-type-options']).toBe('nosniff');
    expect(response.headers['x-powered-by']).toBeUndefined();
  });
});
