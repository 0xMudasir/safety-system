import type { z } from 'zod';
import { HttpStatus } from '../http/http-status.ts';

/** Who may call an endpoint (SRS 5.3 Auth column). */
export const ApiAccess = {
  PUBLIC: 'public',
  /** A user token with a verified email address, of an account that isn't suspended. */
  USER: 'user',
  /** A user token with the admin claim (CON-5). */
  ADMIN: 'admin',
} as const;
export type ApiAccess = (typeof ApiAccess)[keyof typeof ApiAccess];

export const HttpMethod = {
  GET: 'get',
  PUT: 'put',
  PATCH: 'patch',
  POST: 'post',
  DELETE: 'delete',
} as const;
export type HttpMethod = (typeof HttpMethod)[keyof typeof HttpMethod];

/** The schema an endpoint gives validateRequest: its path parameters, query and body. */
export type RequestSchema = z.ZodObject<{
  params: z.ZodObject;
  /** A plain object, or one with a transform (z.object(...).transform(...)). */
  query: z.ZodObject | z.ZodPipe;
  body?: z.ZodType;
}>;

/** One endpoint of SRS 5.3, as the API documentation describes it (MNT-3). */
export interface ApiOperation {
  /** The SRS 5.3 ID, for example API-10. */
  readonly id: string;
  readonly method: HttpMethod;
  /** The route below the API base path, as Express matches it: /journeys/:id, /admin/users. */
  readonly path: string;
  readonly summary: string;
  /** Groups the endpoints of one module in the documentation. */
  readonly tag: string;
  readonly access: ApiAccess;
  /** Undefined when the endpoint takes no input. */
  readonly request?: RequestSchema;
  readonly success: {
    readonly status: HttpStatus;
    readonly description: string;
    /** Undefined for 204 No Content. */
    readonly body?: z.ZodType;
  };
  /** Errors of this endpoint itself. 400 for input, 401 and 403 for access, and 500 are added. */
  readonly errors?: readonly HttpStatus[];
}

/** Every status an endpoint can answer with: its success, then its errors in order. */
export function documentedStatuses(operation: ApiOperation): HttpStatus[] {
  const statuses = new Set<HttpStatus>([operation.success.status]);
  if (operation.request !== undefined) {
    statuses.add(HttpStatus.BAD_REQUEST);
  }
  if (operation.access !== ApiAccess.PUBLIC) {
    statuses.add(HttpStatus.UNAUTHORIZED);
    statuses.add(HttpStatus.FORBIDDEN);
  }
  for (const status of operation.errors ?? []) {
    statuses.add(status);
  }
  statuses.add(HttpStatus.INTERNAL_SERVER_ERROR);
  return [...statuses].sort((first, second) => first - second);
}

/** /journeys/:id → /journeys/{id}, as OpenAPI writes path parameters. */
export function toOpenApiPath(path: string): string {
  return path.replace(/:(\w+)/g, '{$1}');
}
