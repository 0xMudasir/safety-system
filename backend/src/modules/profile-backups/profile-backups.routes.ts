import { Router } from 'express';
import { ApiRoute } from '../../config/constants.ts';
import { validateRequest } from '../../core/http/validate-request.ts';
import type { ProfileBackupsController } from './profile-backups.controller.ts';
import { putProfileBackupRequest } from './profile-backups.schemas.ts';

/** API-24 to API-26. Mounted with the user routers, so each needs a user token (SRS 5.3). */
export function createProfileBackupsRouter(controller: ProfileBackupsController): Router {
  const router = Router();
  router.put(
    ApiRoute.ME_PROFILE_BACKUP,
    validateRequest(putProfileBackupRequest, controller.putProfileBackup),
  );
  router.get(ApiRoute.ME_PROFILE_BACKUP, controller.getProfileBackup);
  router.delete(ApiRoute.ME_PROFILE_BACKUP, controller.deleteProfileBackup);
  return router;
}
