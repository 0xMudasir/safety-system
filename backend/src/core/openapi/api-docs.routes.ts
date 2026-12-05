import { Router } from 'express';
import { ApiRoute } from '../../config/constants.ts';
import { HttpStatus } from '../http/http-status.ts';
import type { OpenApiDocument } from './openapi-document.ts';

/**
 * GET /docs: the OpenAPI document (MNT-3). Public and served in development only, so the
 * production server doesn't publish its API description (DECISIONS D-021).
 */
export function createApiDocsRouter(document: OpenApiDocument): Router {
  const router = Router();
  router.get(ApiRoute.DOCS, (_request, response) => {
    response.status(HttpStatus.OK).json(document);
  });
  return router;
}
