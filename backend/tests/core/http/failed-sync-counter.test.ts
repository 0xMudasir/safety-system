import { Router } from 'express';
import request from 'supertest';
import { describe, expect, it, vi } from 'vitest';
import { AppError } from '../../../src/core/errors/app-error.ts';
import { ErrorCode } from '../../../src/core/errors/error-code.ts';
import { TestToken } from '../../support/auth/fake-token-verifier.ts';
import { buildTestApp } from '../../support/build-test-app.ts';

const USER = `Bearer ${TestToken.USER}`;

/** A sync endpoint that succeeds, except for the record "rejected". */
function syncRouter(): Router {
  const router = Router();
  router.put('/records/:id', (request, response) => {
    if (request.params.id === 'rejected') {
      throw new AppError(ErrorCode.VALIDATION_FAILED, 'Rejected record');
    }
    response.status(200).json({ id: request.params.id });
  });
  router.get('/records/:id', () => {
    throw new AppError(ErrorCode.NOT_FOUND, 'No such record');
  });
  return router;
}

describe('Failed sync requests (API-31, DECISIONS B-4)', () => {
  it('API-31 counts a sync request the backend answers with an error (400)', async () => {
    const { app, failedSyncs } = buildTestApp({ userRouters: [syncRouter()] });

    const response = await request(app).put('/api/v1/records/rejected').set('Authorization', USER);

    expect(response.status).toBe(400);
    await vi.waitFor(() => {
      expect(failedSyncs.failures).toBe(1);
    });
  });

  it('API-31 counts a sync request refused for its token (401)', async () => {
    const { app, failedSyncs } = buildTestApp({ userRouters: [syncRouter()] });

    const response = await request(app).put('/api/v1/records/record-1');

    expect(response.status).toBe(401);
    await vi.waitFor(() => {
      expect(failedSyncs.failures).toBe(1);
    });
  });

  it('API-31 counts neither a successful sync, a failed read nor an admin request', async () => {
    const { app, failedSyncs } = buildTestApp({ userRouters: [syncRouter()] });

    await request(app).put('/api/v1/records/record-1').set('Authorization', USER).expect(200);
    await request(app).get('/api/v1/records/record-1').set('Authorization', USER).expect(404);
    await request(app).put('/api/v1/admin/defaults').set('Authorization', USER).expect(403);

    expect(failedSyncs.failures).toBe(0);
  });

  it('SED-15 logs at ERROR when a failure cannot be counted, and still answers as usual', async () => {
    const { app, logger } = buildTestApp({
      userRouters: [syncRouter()],
      failedSyncRecorder: { recordFailure: () => Promise.reject(new Error('database is down')) },
    });

    const response = await request(app).put('/api/v1/records/rejected').set('Authorization', USER);

    expect(response.status).toBe(400);
    await vi.waitFor(() => {
      expect(logger.entriesAt('error')).toEqual([
        expect.objectContaining({ message: 'A failed sync request could not be counted' }),
      ]);
    });
  });
});
