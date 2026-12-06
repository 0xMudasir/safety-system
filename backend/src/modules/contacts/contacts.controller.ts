import type { Request, Response } from 'express';
import { getSignedInUser } from '../../core/auth/signed-in-user.ts';
import { HttpStatus } from '../../core/http/http-status.ts';
import type { ValidatedHandler } from '../../core/http/validate-request.ts';
import type {
  AcceptInviteRequest,
  DeleteContactRequest,
  PreviewInviteRequest,
  PutContactRequest,
} from './contacts.schemas.ts';
import type { ContactsService } from './contacts.service.ts';

export class ContactsController {
  private readonly contactsService: ContactsService;

  constructor(contactsService: ContactsService) {
    this.contactsService = contactsService;
  }

  /** API-06 GET /contacts → 200 list */
  listContacts = async (request: Request, response: Response): Promise<void> => {
    const contacts = await this.contactsService.listContacts(getSignedInUser(request).id);
    response.status(HttpStatus.OK).json(contacts);
  };

  /** API-07 PUT /contacts/{id} → 200 contact, with inviteCode while the invite is open */
  putContact: ValidatedHandler<PutContactRequest> = async ({ params, body }, request, response) => {
    const contact = await this.contactsService.saveContact(
      getSignedInUser(request).id,
      params.id,
      body,
    );
    response.status(HttpStatus.OK).json(contact);
  };

  /** API-08 DELETE /contacts/{id} → 204 */
  deleteContact: ValidatedHandler<DeleteContactRequest> = async ({ params }, request, response) => {
    await this.contactsService.removeContact(getSignedInUser(request).id, params.id);
    response.status(HttpStatus.NO_CONTENT).end();
  };

  /** API-09 POST /invites/accept → 200 the link, now active */
  acceptInvite: ValidatedHandler<AcceptInviteRequest> = async ({ body }, request, response) => {
    const link = await this.contactsService.acceptInvite(
      getSignedInUser(request).id,
      body.inviteCode,
    );
    response.status(HttpStatus.OK).json(link);
  };

  /** API-36 POST /invites/preview → 200 whose invite it is */
  previewInvite: ValidatedHandler<PreviewInviteRequest> = async ({ body }, request, response) => {
    const invite = await this.contactsService.previewInvite(
      getSignedInUser(request).id,
      body.inviteCode,
    );
    response.status(HttpStatus.OK).json(invite);
  };
}
