import express, { type Request } from 'express';
import { afterEach } from 'vitest';
import { z } from 'zod';
import { API_OPERATIONS } from '../../../src/api-operations.ts';
import { API_BASE_PATH } from '../../../src/config/constants.ts';
import { HttpStatus } from '../../../src/core/http/http-status.ts';
import { documentedStatuses, type ApiOperation } from '../../../src/core/openapi/api-operation.ts';
import { errorResponse } from '../../../src/core/openapi/response-fields.ts';

/**
 * Test setup (vitest.config.ts): every JSON answer the API tests receive is checked
 * against the API documentation (MNT-3), so the two can't drift apart:
 * - every error has the SRS 5.3 error body;
 * - an endpoint answers only with a status its documentation lists;
 * - its success body matches the documented schema, with no extra fields.
 * A test whose answer breaks one of these fails, with the reason.
 */

function escapeForPattern(text: string): string {
  return text.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

/** /journeys/:id → ^/api/v1/journeys/[^/]+$ */
function patternOf(operation: ApiOperation): RegExp {
  const parts = operation.path
    .split(/(:\w+)/)
    .map((part) => (part.startsWith(':') ? '[^/]+' : escapeForPattern(part)));
  return new RegExp(`^${escapeForPattern(API_BASE_PATH)}${parts.join('')}$`);
}

const MATCHERS = API_OPERATIONS.map((operation) => ({ operation, pattern: patternOf(operation) }));

function operationOf(request: Request): ApiOperation | undefined {
  const path = request.originalUrl.split('?')[0] ?? '';
  const method = request.method.toLowerCase();
  return MATCHERS.find(
    ({ operation, pattern }) => operation.method === method && pattern.test(path),
  )?.operation;
}

function violationOf(request: Request, status: number, body: unknown): string | undefined {
  const json: unknown = body === undefined ? null : JSON.parse(JSON.stringify(body));
  const where = `${request.method} ${request.originalUrl}`;
  if (status >= HttpStatus.BAD_REQUEST) {
    const error = errorResponse.safeParse(json);
    if (!error.success) {
      return `${where} answered ${String(status)} without the error body: ${z.prettifyError(error.error)}`;
    }
  }
  const operation = operationOf(request);
  if (operation === undefined) {
    return undefined;
  }
  if (!documentedStatuses(operation).some((documented) => documented === status)) {
    return `${operation.id} ${where} answered ${String(status)}, which its documentation doesn't list`;
  }
  if (status !== operation.success.status) {
    return undefined;
  }
  const schema = operation.success.body;
  if (schema === undefined) {
    return `${operation.id} ${where} answered with a body, but its documentation has none`;
  }
  const result = schema.safeParse(json);
  return result.success
    ? undefined
    : `${operation.id} ${where} answered a body unlike its documentation: ${z.prettifyError(result.error)}`;
}

/** Express's json, wrapped once per worker; the violations are shared by its test files. */
type CheckedJson = express.Response['json'] & { readonly violations: string[] };

/** Wraps Express's json the first time; later test files of the worker reuse the wrapper. */
function installCheck(): string[] {
  const installed = express.response.json as Partial<CheckedJson>;
  if (installed.violations !== undefined) {
    return installed.violations;
  }
  const violations: string[] = [];
  const sendJson = express.response.json;
  express.response.json = Object.assign(
    function checkedJson(this: express.Response, body?: unknown) {
      const violation = violationOf(this.req, this.statusCode, body);
      if (violation !== undefined) {
        violations.push(violation);
      }
      return sendJson.call(this, body);
    },
    { violations },
  );
  return violations;
}

const violations = installCheck();

afterEach(() => {
  const found = violations.splice(0);
  if (found.length > 0) {
    throw new Error(`The API answered unlike its documentation (MNT-3):\n${found.join('\n')}`);
  }
});
