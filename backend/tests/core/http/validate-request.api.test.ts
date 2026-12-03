import { Router } from 'express';
import request from 'supertest';
import { describe, expect, it, vi } from 'vitest';
import { z } from 'zod';
import { validateRequest } from '../../../src/core/http/validate-request.ts';
import { buildTestApp } from '../../support/build-test-app.ts';

const putItemRequest = z.object({
  params: z.object({ itemId: z.uuid() }),
  query: z.object({}),
  body: z.object({
    name: z.string().min(1),
    count: z.number().int().positive(),
  }),
});
type PutItemRequest = z.output<typeof putItemRequest>;

const ITEM_ID = '0b7f3c1e-6d2a-4f5b-9c8d-1e2f3a4b5c6d';

function itemRouter(handler: (input: PutItemRequest) => void): Router {
  const router = Router();
  router.put(
    '/test/items/:itemId',
    validateRequest(putItemRequest, (input, _request, response) => {
      handler(input);
      response.json(input.body);
    }),
  );
  return router;
}

describe('validateRequest', () => {
  it('SED-8 passes the parsed params and body to the handler', async () => {
    const handler = vi.fn<(input: PutItemRequest) => void>();
    const { app } = buildTestApp({ publicRouters: [itemRouter(handler)] });

    const response = await request(app)
      .put(`/api/v1/test/items/${ITEM_ID}`)
      .send({ name: 'first', count: 2, unknownField: true });

    expect(response.status).toBe(200);
    expect(handler).toHaveBeenCalledWith({
      params: { itemId: ITEM_ID },
      query: {},
      body: { name: 'first', count: 2 },
    });
  });

  it('SED-8 rejects invalid fields with 400 VALIDATION_FAILED, naming the fields but not their values', async () => {
    const handler = vi.fn<(input: PutItemRequest) => void>();
    const { app, logger } = buildTestApp({ publicRouters: [itemRouter(handler)] });

    const response = await request(app)
      .put('/api/v1/test/items/not-a-uuid')
      .send({ name: 'private-value', count: -7 });

    expect(response.status).toBe(400);
    const body = response.body as { error: { code: string; message: string } };
    expect(body.error.code).toBe('VALIDATION_FAILED');
    expect(body.error.message).toContain('params.itemId');
    expect(body.error.message).toContain('body.count');
    expect(body.error.message).not.toContain('not-a-uuid');
    expect(body.error.message).not.toContain('-7');
    expect(handler).not.toHaveBeenCalled();
    expect(JSON.stringify(logger.entries)).not.toContain('private-value');
  });

  it('SED-8 rejects a missing body with 400 VALIDATION_FAILED', async () => {
    const handler = vi.fn<(input: PutItemRequest) => void>();
    const { app } = buildTestApp({ publicRouters: [itemRouter(handler)] });

    const response = await request(app).put(`/api/v1/test/items/${ITEM_ID}`);

    expect(response.status).toBe(400);
    expect(handler).not.toHaveBeenCalled();
  });
});
