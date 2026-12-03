import request from 'supertest';
import { describe, expect, it } from 'vitest';
import { buildTestApp } from '../../support/build-test-app.ts';

describe('GET /api/v1/health', () => {
  it('API-01 returns 200 { status: "ok" } without a sign-in token', async () => {
    const { app } = buildTestApp();

    const response = await request(app).get('/api/v1/health');

    expect(response.status).toBe(200);
    expect(response.headers['content-type']).toMatch(/^application\/json/);
    expect(response.body).toEqual({ status: 'ok' });
  });

  it('API-01 is served only under the /api/v1 base path (SRS 5.3)', async () => {
    const { app } = buildTestApp();

    const response = await request(app).get('/health');

    expect(response.status).toBe(404);
  });
});
