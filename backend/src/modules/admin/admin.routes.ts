import { Router } from 'express';
import { AdminRoute } from '../../config/constants.ts';
import { validateRequest } from '../../core/http/validate-request.ts';
import type { AdminController } from './admin.controller.ts';
import {
  deleteUserRequest,
  listUsersRequest,
  logPageRequest,
  patchUserRequest,
  putDefaultsRequest,
  statsRequest,
} from './admin.schemas.ts';

/**
 * API-27 to API-35. Mounted under /admin behind requireAdmin, so each needs a token with
 * the admin claim (CON-5). There is no endpoint for locations, journeys, incidents,
 * contacts or voice (SED-9).
 */
export function createAdminRouter(controller: AdminController): Router {
  const router = Router();
  router.get(AdminRoute.USERS, validateRequest(listUsersRequest, controller.listUsers));
  router.patch(AdminRoute.USER, validateRequest(patchUserRequest, controller.patchUser));
  router.delete(AdminRoute.USER, validateRequest(deleteUserRequest, controller.deleteUser));
  router.get(AdminRoute.HEALTH, controller.getHealth);
  router.get(AdminRoute.STATS, validateRequest(statsRequest, controller.getStats));
  router.get(
    AdminRoute.SECURITY_LOGS,
    validateRequest(logPageRequest, controller.listSecurityLogs),
  );
  router.get(AdminRoute.ACTIVITY_LOG, validateRequest(logPageRequest, controller.listActivityLog));
  router.get(AdminRoute.DEFAULTS, controller.getDefaults);
  router.put(AdminRoute.DEFAULTS, validateRequest(putDefaultsRequest, controller.putDefaults));
  return router;
}
