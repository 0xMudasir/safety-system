import type { Request, Response } from 'express';
import { getSignedInUser } from '../../core/auth/signed-in-user.ts';
import { HttpStatus } from '../../core/http/http-status.ts';
import type { ValidatedHandler } from '../../core/http/validate-request.ts';
import type {
  DeleteUserRequest,
  ListUsersRequest,
  LogPageRequest,
  PatchUserRequest,
  PutDefaultsRequest,
  StatsRequest,
} from './admin.schemas.ts';
import type { AdminService } from './admin.service.ts';

/** The admin endpoints; requireAdmin has checked the admin claim before any of them runs. */
export class AdminController {
  private readonly adminService: AdminService;

  constructor(adminService: AdminService) {
    this.adminService = adminService;
  }

  /** API-27 GET /admin/users → 200 list */
  listUsers: ValidatedHandler<ListUsersRequest> = async ({ query }, request, response) => {
    const users = await this.adminService.listUsers(adminIdOf(request), query);
    response.status(HttpStatus.OK).json(users);
  };

  /** API-28 PATCH /admin/users/{id} → 200 user */
  patchUser: ValidatedHandler<PatchUserRequest> = async ({ params, body }, request, response) => {
    const user = await this.adminService.setAccountStatus(
      adminIdOf(request),
      params.id,
      body.accountStatus,
    );
    response.status(HttpStatus.OK).json(user);
  };

  /** API-29 DELETE /admin/users/{id} → 204 */
  deleteUser: ValidatedHandler<DeleteUserRequest> = async ({ params }, request, response) => {
    await this.adminService.deleteUser(adminIdOf(request), params.id);
    response.status(HttpStatus.NO_CONTENT).end();
  };

  /** API-30 GET /admin/health → 200 status per component */
  getHealth = async (request: Request, response: Response): Promise<void> => {
    const health = await this.adminService.checkHealth(adminIdOf(request));
    response.status(HttpStatus.OK).json(health);
  };

  /** API-31 GET /admin/stats → 200 totals */
  getStats: ValidatedHandler<StatsRequest> = async ({ query }, request, response) => {
    const stats = await this.adminService.getStats(adminIdOf(request), query);
    response.status(HttpStatus.OK).json(stats);
  };

  /** API-32 GET /admin/security-logs → 200 list */
  listSecurityLogs: ValidatedHandler<LogPageRequest> = async ({ query }, request, response) => {
    const entries = await this.adminService.listSecurityLogs(adminIdOf(request), query);
    response.status(HttpStatus.OK).json(entries);
  };

  /** API-33 GET /admin/activity-log → 200 list */
  listActivityLog: ValidatedHandler<LogPageRequest> = async ({ query }, request, response) => {
    const entries = await this.adminService.listActivityLog(adminIdOf(request), query);
    response.status(HttpStatus.OK).json(entries);
  };

  /** API-34 GET /admin/defaults → 200 defaults */
  getDefaults = async (request: Request, response: Response): Promise<void> => {
    const defaults = await this.adminService.getDefaults(adminIdOf(request));
    response.status(HttpStatus.OK).json(defaults);
  };

  /** API-35 PUT /admin/defaults → 200 defaults */
  putDefaults: ValidatedHandler<PutDefaultsRequest> = async ({ body }, request, response) => {
    const defaults = await this.adminService.setDefaults(adminIdOf(request), body);
    response.status(HttpStatus.OK).json(defaults);
  };
}

/** The admin's Firebase UID, from the verified token; the activity log names it (SED-9). */
function adminIdOf(request: Request): string {
  return getSignedInUser(request).id;
}
