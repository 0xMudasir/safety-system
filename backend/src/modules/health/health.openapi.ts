import { z } from 'zod';
import { ApiRoute } from '../../config/constants.ts';
import { HttpStatus } from '../../core/http/http-status.ts';
import { ApiAccess, HttpMethod, type ApiOperation } from '../../core/openapi/api-operation.ts';
import { HealthStatus } from './health.service.ts';

const healthReportResponse = z.strictObject({ status: z.enum(HealthStatus) });

/** API-01 (MNT-3). */
export const healthOperations: readonly ApiOperation[] = [
  {
    id: 'API-01',
    method: HttpMethod.GET,
    path: ApiRoute.HEALTH,
    summary: 'Check that the backend is running',
    tag: 'Health',
    access: ApiAccess.PUBLIC,
    success: {
      status: HttpStatus.OK,
      description: 'The backend is running.',
      body: healthReportResponse,
    },
  },
];
