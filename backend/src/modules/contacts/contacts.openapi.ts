import { z } from 'zod';
import { ApiRoute } from '../../config/constants.ts';
import { HttpStatus } from '../../core/http/http-status.ts';
import { ApiAccess, HttpMethod, type ApiOperation } from '../../core/openapi/api-operation.ts';
import { timestampResponse } from '../../core/openapi/response-fields.ts';
import { ContactStatus } from './contacts.model.ts';
import {
  acceptInviteRequest,
  deleteContactRequest,
  previewInviteRequest,
  putContactRequest,
} from './contacts.schemas.ts';

const TAG = 'Trusted contacts';

const contactFields = {
  id: z.uuid(),
  contactName: z.string(),
  phoneNumber: z.string(),
  sosSharing: z.boolean(),
  voiceAuthorized: z.boolean(),
  status: z.enum(ContactStatus),
};

/** API-06 to API-09, and API-36 added in F9 (MNT-3, D-031). */
export const contactsOperations: readonly ApiOperation[] = [
  {
    id: 'API-06',
    method: HttpMethod.GET,
    path: ApiRoute.CONTACTS,
    summary: 'List the trusted contacts',
    tag: TAG,
    access: ApiAccess.USER,
    success: {
      status: HttpStatus.OK,
      description: 'The contacts.',
      body: z.array(z.strictObject(contactFields)),
    },
  },
  {
    id: 'API-07',
    method: HttpMethod.PUT,
    path: ApiRoute.CONTACT,
    summary: 'Add or edit a trusted contact',
    tag: TAG,
    access: ApiAccess.USER,
    request: putContactRequest,
    success: {
      status: HttpStatus.OK,
      description: 'The contact, with its invite code while the invite is open.',
      body: z.strictObject({ ...contactFields, inviteCode: z.string().optional() }),
    },
    errors: [HttpStatus.CONFLICT],
  },
  {
    id: 'API-08',
    method: HttpMethod.DELETE,
    path: ApiRoute.CONTACT,
    summary: 'Remove a trusted contact',
    tag: TAG,
    access: ApiAccess.USER,
    request: deleteContactRequest,
    success: { status: HttpStatus.NO_CONTENT, description: 'Removed.' },
    errors: [HttpStatus.NOT_FOUND],
  },
  {
    id: 'API-09',
    method: HttpMethod.POST,
    path: ApiRoute.INVITES_ACCEPT,
    summary: 'Accept an invite to become a trusted contact',
    tag: TAG,
    access: ApiAccess.USER,
    request: acceptInviteRequest,
    success: {
      status: HttpStatus.OK,
      description: 'The link, now active.',
      body: z.strictObject({
        id: z.uuid(),
        ownerName: z.string(),
        status: z.enum(ContactStatus),
        acceptedAt: timestampResponse,
      }),
    },
    errors: [HttpStatus.NOT_FOUND, HttpStatus.CONFLICT],
  },
  {
    id: 'API-36',
    method: HttpMethod.POST,
    path: ApiRoute.INVITES_PREVIEW,
    summary: 'See whose invite a code is, before accepting it',
    tag: TAG,
    access: ApiAccess.USER,
    request: previewInviteRequest,
    success: {
      status: HttpStatus.OK,
      description: 'The name of the person who sent the invite.',
      body: z.strictObject({ ownerName: z.string() }),
    },
    errors: [HttpStatus.NOT_FOUND, HttpStatus.CONFLICT],
  },
];
