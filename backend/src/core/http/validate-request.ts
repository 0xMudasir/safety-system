import type { Request, RequestHandler, Response } from 'express';
import type { z } from 'zod';
import { AppError } from '../errors/app-error.ts';
import { ErrorCode } from '../errors/error-code.ts';
import { ErrorMessage } from '../errors/error-message.ts';

/**
 * A controller method that receives the request already validated and typed.
 * `Input` is the parsed `{ params, query, body }` object.
 */
export type ValidatedHandler<Input> = (
  input: Input,
  request: Request,
  response: Response,
) => void | Promise<void>;

/** Names the fields that failed, never their values (SED-8). */
export function describeInvalidFields(error: z.ZodError): string {
  const fieldPaths = new Set(error.issues.map((issue) => issue.path.map(String).join('.')));
  return `${ErrorMessage.INVALID_REQUEST_FIELDS}: ${[...fieldPaths].join(', ')}`;
}

/**
 * Request validation for a route (SED-8). One zod schema describes the route's
 * `{ params, query, body }`. A request that fails it is rejected with 400
 * VALIDATION_FAILED before the controller runs; otherwise the controller receives the
 * parsed, typed input.
 *
 * Usage: `router.put(path, validateRequest(putContactRequest, controller.putContact))`
 */
export function validateRequest<Schema extends z.ZodType>(
  schema: Schema,
  handler: ValidatedHandler<z.output<Schema>>,
): RequestHandler {
  return async (request, response) => {
    const result = schema.safeParse({
      params: request.params,
      query: request.query,
      body: request.body as unknown,
    });
    if (!result.success) {
      throw new AppError(ErrorCode.VALIDATION_FAILED, describeInvalidFields(result.error));
    }
    await handler(result.data, request, response);
  };
}
