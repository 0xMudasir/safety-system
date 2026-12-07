import { Router } from 'express';
import { ApiRoute } from '../../config/constants.ts';
import { validateRequest } from '../../core/http/validate-request.ts';
import type { ContactsController } from './contacts.controller.ts';
import {
  acceptInviteRequest,
  deleteContactRequest,
  previewInviteRequest,
  putContactRequest,
} from './contacts.schemas.ts';

/** API-06 to API-09 and API-36. Mounted with the user routers, so each needs a user token (SRS 5.3). */
export function createContactsRouter(controller: ContactsController): Router {
  const router = Router();
  router.get(ApiRoute.CONTACTS, controller.listContacts);
  router.put(ApiRoute.CONTACT, validateRequest(putContactRequest, controller.putContact));
  router.delete(ApiRoute.CONTACT, validateRequest(deleteContactRequest, controller.deleteContact));
  router.post(
    ApiRoute.INVITES_ACCEPT,
    validateRequest(acceptInviteRequest, controller.acceptInvite),
  );
  router.post(
    ApiRoute.INVITES_PREVIEW,
    validateRequest(previewInviteRequest, controller.previewInvite),
  );
  return router;
}
