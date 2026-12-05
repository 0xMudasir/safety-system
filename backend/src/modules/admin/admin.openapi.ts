import { z } from 'zod';
import { AdminRoute, ApiRoute } from '../../config/constants.ts';
import { SecurityEventType } from '../../core/auth/security-event.ts';
import { HttpStatus } from '../../core/http/http-status.ts';
import { ApiAccess, HttpMethod, type ApiOperation } from '../../core/openapi/api-operation.ts';
import { timestampResponse } from '../../core/openapi/response-fields.ts';
import { HealthComponent } from '../../integrations/health/health-probe.ts';
import { ComponentStatus } from '../health/health.service.ts';
import { safetyPreferencesResponse } from '../system-defaults/system-defaults.openapi.ts';
import { adminUserResponse } from '../users/users.openapi.ts';
import { AdminAction } from './admin.model.ts';
import {
  deleteUserRequest,
  listUsersRequest,
  logPageRequest,
  patchUserRequest,
  putDefaultsRequest,
  statsRequest,
} from './admin.schemas.ts';

const TAG = 'Admin';

function adminPath(route: (typeof AdminRoute)[keyof typeof AdminRoute]): string {
  return `${ApiRoute.ADMIN}${route}`;
}

const totalResponse = z.int().min(0);

/** API-27 to API-35 (MNT-3). Every call is one admin activity log entry (SED-9). */
export const adminOperations: readonly ApiOperation[] = [
  {
    id: 'API-27',
    method: HttpMethod.GET,
    path: adminPath(AdminRoute.USERS),
    summary: 'List users, 50 a page, with phone numbers masked',
    tag: TAG,
    access: ApiAccess.ADMIN,
    request: listUsersRequest,
    success: { status: HttpStatus.OK, description: 'The users.', body: z.array(adminUserResponse) },
  },
  {
    id: 'API-28',
    method: HttpMethod.PATCH,
    path: adminPath(AdminRoute.USER),
    summary: 'Suspend or reactivate an account',
    tag: TAG,
    access: ApiAccess.ADMIN,
    request: patchUserRequest,
    success: { status: HttpStatus.OK, description: 'The user.', body: adminUserResponse },
    errors: [HttpStatus.NOT_FOUND],
  },
  {
    id: 'API-29',
    method: HttpMethod.DELETE,
    path: adminPath(AdminRoute.USER),
    summary: 'Delete an account, its data and its Firebase account',
    tag: TAG,
    access: ApiAccess.ADMIN,
    request: deleteUserRequest,
    success: { status: HttpStatus.NO_CONTENT, description: 'Deleted. A 500 can be retried.' },
    errors: [HttpStatus.NOT_FOUND],
  },
  {
    id: 'API-30',
    method: HttpMethod.GET,
    path: adminPath(AdminRoute.HEALTH),
    summary: 'Status of the API, database, signaling and TURN server',
    tag: TAG,
    access: ApiAccess.ADMIN,
    success: {
      status: HttpStatus.OK,
      description: 'Each component, up or down.',
      body: z.strictObject({
        checkedAt: timestampResponse,
        components: z.array(
          z.strictObject({ name: z.enum(HealthComponent), status: z.enum(ComponentStatus) }),
        ),
      }),
    },
  },
  {
    id: 'API-31',
    method: HttpMethod.GET,
    path: adminPath(AdminRoute.STATS),
    summary: 'Totals of alerts, voice sessions and failed sync requests',
    tag: TAG,
    access: ApiAccess.ADMIN,
    request: statsRequest,
    success: {
      status: HttpStatus.OK,
      description: 'Totals only, over the period (both ends included).',
      body: z.strictObject({
        alerts: z.strictObject({
          sent: totalResponse,
          successful: totalResponse,
          failed: totalResponse,
          retried: totalResponse,
        }),
        voiceSessions: z.strictObject({ connected: totalResponse, failed: totalResponse }),
        failedSyncRequests: totalResponse,
      }),
    },
  },
  {
    id: 'API-32',
    method: HttpMethod.GET,
    path: adminPath(AdminRoute.SECURITY_LOGS),
    summary: 'Security log of the last 90 days, newest first, 50 a page',
    tag: TAG,
    access: ApiAccess.ADMIN,
    request: logPageRequest,
    success: {
      status: HttpStatus.OK,
      description: 'The entries.',
      body: z.array(
        z.strictObject({
          id: z.uuid(),
          eventType: z.enum(SecurityEventType),
          userId: z.string().nullable(),
          endpoint: z.string(),
          occurredAt: timestampResponse,
        }),
      ),
    },
  },
  {
    id: 'API-33',
    method: HttpMethod.GET,
    path: adminPath(AdminRoute.ACTIVITY_LOG),
    summary: 'Admin activity log of the last 90 days, newest first, 50 a page',
    tag: TAG,
    access: ApiAccess.ADMIN,
    request: logPageRequest,
    success: {
      status: HttpStatus.OK,
      description: 'The entries.',
      body: z.array(
        z.strictObject({
          id: z.uuid(),
          adminId: z.string(),
          action: z.enum(AdminAction),
          targetUserId: z.string().nullable(),
          performedAt: timestampResponse,
        }),
      ),
    },
  },
  {
    id: 'API-34',
    method: HttpMethod.GET,
    path: adminPath(AdminRoute.DEFAULTS),
    summary: 'Get the system default settings',
    tag: TAG,
    access: ApiAccess.ADMIN,
    success: {
      status: HttpStatus.OK,
      description: 'The defaults.',
      body: safetyPreferencesResponse,
    },
  },
  {
    id: 'API-35',
    method: HttpMethod.PUT,
    path: adminPath(AdminRoute.DEFAULTS),
    summary: 'Change the system default settings',
    tag: TAG,
    access: ApiAccess.ADMIN,
    request: putDefaultsRequest,
    success: {
      status: HttpStatus.OK,
      description: 'The defaults.',
      body: safetyPreferencesResponse,
    },
  },
];
