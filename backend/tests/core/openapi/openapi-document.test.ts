import type { Router } from 'express';
import request from 'supertest';
import { describe, expect, it } from 'vitest';
import { API_OPERATIONS } from '../../../src/api-operations.ts';
import { NodeEnvironment } from '../../../src/config/config.ts';
import { ApiRoute } from '../../../src/config/constants.ts';
import {
  createAdminRouters,
  createPublicRouters,
  createUserRouters,
} from '../../../src/container.ts';
import { buildOpenApiDocument } from '../../../src/core/openapi/openapi-document.ts';
import type { QueryRunner } from '../../../src/db/query-runner.ts';
import { buildTestApp } from '../../support/build-test-app.ts';
import { buildTestServices } from '../../support/build-test-services.ts';

/** The routers are only built here, never called, so no database is needed. */
const NO_DATABASE: QueryRunner = {
  many: () => Promise.reject(new Error('no database in this test')),
  one: () => Promise.reject(new Error('no database in this test')),
  execute: () => Promise.reject(new Error('no database in this test')),
};

const services = buildTestServices(NO_DATABASE);
const document = buildOpenApiDocument(API_OPERATIONS);

interface RouteLayer {
  readonly route?: { readonly path: string; readonly methods: Readonly<Record<string, boolean>> };
}

/** "get /journeys/:id" for every route of the routers, below the given prefix. */
function routesOf(routers: readonly Router[], prefix = ''): string[] {
  return routers.flatMap((router) =>
    // Express's types leave out route.methods, which Express 5 keeps on every route.
    (router.stack as unknown as RouteLayer[]).flatMap(({ route }) =>
      route === undefined
        ? []
        : Object.keys(route.methods).map((method) => `${method} ${prefix}${route.path}`),
    ),
  );
}

interface DocumentedOperation {
  operationId?: string;
  security?: unknown[];
  parameters?: { name: string; in: string }[];
  requestBody?: unknown;
  responses: Record<string, unknown>;
}

function documentedOperations(): DocumentedOperation[] {
  return Object.values(document.paths ?? {}).flatMap((pathItem) =>
    Object.values(pathItem as Record<string, DocumentedOperation>),
  );
}

describe('API documentation (MNT-3, DECISIONS A2.3)', () => {
  it('MNT-3 documents API-01 to API-35, each once', () => {
    const ids = documentedOperations().map((operation) => operation.operationId);

    expect(ids.sort()).toEqual(
      Array.from({ length: 35 }, (_, index) => `API-${String(index + 1).padStart(2, '0')}`),
    );
  });

  it('MNT-3 documents every route the app serves, and no other', () => {
    const served = [
      ...routesOf(createPublicRouters(services, NodeEnvironment.PRODUCTION)),
      ...routesOf(createUserRouters(services)),
      ...routesOf(createAdminRouters(services), ApiRoute.ADMIN),
    ];

    expect(served.sort()).toEqual(
      API_OPERATIONS.map((operation) => `${operation.method} ${operation.path}`).sort(),
    );
  });

  it('MNT-3 gives each endpoint its method, path, request, success response and error codes', () => {
    const putJourney = document.paths?.['/journeys/{id}']?.put as DocumentedOperation;

    expect(putJourney.parameters).toEqual([expect.objectContaining({ name: 'id', in: 'path' })]);
    expect(putJourney.requestBody).toBeDefined();
    expect(Object.keys(putJourney.responses)).toEqual(['200', '400', '401', '403', '500']);
    expect(putJourney.responses['401']).toMatchObject({
      content: { 'application/json': { schema: { $ref: '#/components/schemas/Error' } } },
    });
  });

  it('SEC-1 marks every endpoint but the health check as needing a sign-in token', () => {
    const open = documentedOperations().filter((operation) => operation.security?.length === 0);

    expect(open.map((operation) => operation.operationId)).toEqual(['API-01']);
  });

  it('API-01 documents no 400, 401 or 403 for the open health check, which takes no input', () => {
    const health = document.paths?.['/health']?.get as DocumentedOperation;

    expect(Object.keys(health.responses)).toEqual(['200', '500']);
  });

  it('MNT-3 serves the document at /api/v1/docs in development', async () => {
    const { app } = buildTestApp({
      publicRouters: createPublicRouters(services, NodeEnvironment.DEVELOPMENT),
    });

    const response = await request(app).get('/api/v1/docs');

    expect(response.status).toBe(200);
    expect(response.body).toMatchObject({ openapi: '3.1.0', servers: [{ url: '/api/v1' }] });
  });

  it.each([NodeEnvironment.PRODUCTION, NodeEnvironment.TEST])(
    'SEC-1 does not serve the document in %s: the path needs a token like any other',
    async (nodeEnvironment) => {
      const { app } = buildTestApp({
        publicRouters: createPublicRouters(services, nodeEnvironment),
      });

      const response = await request(app).get('/api/v1/docs');

      expect(response.status).toBe(401);
    },
  );
});
