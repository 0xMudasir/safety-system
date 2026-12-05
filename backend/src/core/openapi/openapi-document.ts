import {
  OpenAPIRegistry,
  OpenApiGeneratorV31,
  type ResponseConfig,
  type RouteConfig,
} from '@asteasolutions/zod-to-openapi';
import { z } from 'zod';
import { API_BASE_PATH, SIGNALING_PATH } from '../../config/constants.ts';
import { HttpStatus } from '../http/http-status.ts';
import {
  ApiAccess,
  documentedStatuses,
  toOpenApiPath,
  type ApiOperation,
  type RequestSchema,
} from './api-operation.ts';
import { errorResponse } from './response-fields.ts';

type ReferenceObject = ReturnType<OpenAPIRegistry['registerComponent']>['ref'];

export type OpenApiDocument = ReturnType<OpenApiGeneratorV31['generateDocument']>;

const SECURITY_SCHEME = 'firebaseIdToken';
const ERROR_SCHEMA = 'Error';

const DOCUMENT_INFO = {
  title: 'Personal Safety & Threat Detection System API',
  version: '1.0.0',
  description: [
    'The REST API of the backend (SRS 5.3). Every endpoint except the health check needs',
    'a Firebase Authentication ID token; the /admin endpoints also need the admin claim.',
    `SOS voice signaling uses Socket.IO at ${SIGNALING_PATH} with the events join, offer,`,
    'answer, ice-candidate and leave (SRS 5.3 Voice Signaling).',
  ].join(' '),
};

const ACCESS_DESCRIPTION: Readonly<Record<ApiAccess, string>> = {
  public: 'No sign-in token.',
  user: 'A user token with a verified email address.',
  admin: 'A token with the admin claim (CON-5).',
};

/** What each error status means; the body is always the error object of SRS 5.3. */
const ERROR_DESCRIPTION: Readonly<Partial<Record<HttpStatus, string>>> = {
  [HttpStatus.BAD_REQUEST]:
    'VALIDATION_FAILED: a missing or invalid field, or a rule of this endpoint is broken.',
  [HttpStatus.UNAUTHORIZED]:
    'UNAUTHENTICATED: the token is missing, invalid or expired, or the email is not verified.',
  [HttpStatus.FORBIDDEN]:
    'FORBIDDEN: a suspended account, a missing admin claim, or a record of another user.',
  [HttpStatus.NOT_FOUND]: 'NOT_FOUND: the record does not exist.',
  [HttpStatus.CONFLICT]: 'CONFLICT: the request clashes with an existing record.',
  [HttpStatus.INTERNAL_SERVER_ERROR]: 'INTERNAL_ERROR: an unexpected server error.',
};

function responseFor(
  operation: ApiOperation,
  status: HttpStatus,
  errorReference: ReferenceObject,
): ResponseConfig {
  if (status === operation.success.status) {
    const { description, body } = operation.success;
    return body === undefined
      ? { description }
      : { description, content: { 'application/json': { schema: body } } };
  }
  return {
    description: ERROR_DESCRIPTION[status] ?? `Error ${String(status)}`,
    content: { 'application/json': { schema: errorReference } },
  };
}

/** The SRS 5.3 error body as a JSON Schema, for the document's one shared Error component. */
function errorJsonSchema(): Record<string, unknown> {
  return Object.fromEntries(
    Object.entries(z.toJSONSchema(errorResponse)).filter(([key]) => key !== '$schema'),
  );
}

/** The path parameters, query and JSON body of a request, as OpenAPI describes them. */
function requestConfig(request: RequestSchema['shape']): NonNullable<RouteConfig['request']> {
  return {
    params: request.params,
    query: request.query,
    ...(request.body === undefined
      ? {}
      : { body: { required: true, content: { 'application/json': { schema: request.body } } } }),
  };
}

/**
 * The OpenAPI 3.1 document of the API (MNT-3), generated from the same zod schemas that
 * validate the requests (DECISIONS A2.3), so the two can't drift apart.
 */
export function buildOpenApiDocument(operations: readonly ApiOperation[]): OpenApiDocument {
  const registry = new OpenAPIRegistry();
  registry.registerComponent('securitySchemes', SECURITY_SCHEME, {
    type: 'http',
    scheme: 'bearer',
    bearerFormat: 'JWT',
    description: 'A Firebase Authentication ID token.',
  });
  const errorReference = registry.registerComponent('schemas', ERROR_SCHEMA, errorJsonSchema()).ref;

  for (const operation of operations) {
    const request = operation.request?.shape;
    registry.registerPath({
      method: operation.method,
      path: toOpenApiPath(operation.path),
      operationId: operation.id,
      summary: `${operation.id} ${operation.summary}`,
      description: ACCESS_DESCRIPTION[operation.access],
      tags: [operation.tag],
      security: operation.access === ApiAccess.PUBLIC ? [] : [{ [SECURITY_SCHEME]: [] }],
      ...(request === undefined ? {} : { request: requestConfig(request) }),
      responses: Object.fromEntries(
        documentedStatuses(operation).map((status) => [
          status,
          responseFor(operation, status, errorReference),
        ]),
      ),
    });
  }

  return new OpenApiGeneratorV31(registry.definitions).generateDocument({
    openapi: '3.1.0',
    info: DOCUMENT_INFO,
    servers: [{ url: API_BASE_PATH }],
  });
}
