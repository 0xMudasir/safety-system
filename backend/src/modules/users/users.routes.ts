import { Router } from 'express';
import { ApiRoute } from '../../config/constants.ts';
import { validateRequest } from '../../core/http/validate-request.ts';
import type { UsersController } from './users.controller.ts';
import { putConsentRequest, putPreferencesRequest, putProfileRequest } from './users.schemas.ts';

/** API-02 to API-05. Mounted with the user routers, so each needs a user token (SRS 5.3). */
export function createUsersRouter(controller: UsersController): Router {
  const router = Router();
  router.get(ApiRoute.ME, controller.getMe);
  router.put(ApiRoute.ME, validateRequest(putProfileRequest, controller.putProfile));
  router.put(
    ApiRoute.ME_PREFERENCES,
    validateRequest(putPreferencesRequest, controller.putPreferences),
  );
  router.put(ApiRoute.ME_CONSENT, validateRequest(putConsentRequest, controller.putConsent));
  return router;
}
