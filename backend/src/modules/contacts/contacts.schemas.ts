import { z } from 'zod';
import { INVITE_CODE_PATTERN, TextLimit } from '../../config/constants.ts';
import {
  e164PhoneNumber,
  noParams,
  noQuery,
  requiredText,
} from '../../core/validation/request-fields.ts';

/** A contact ID, generated on the phone (BR-13). */
const contactParams = z.object({ id: z.uuid() });

/** API-07 PUT /contacts/{id}: add or edit a trusted contact (FR-30, FR-52). */
export const putContactRequest = z.object({
  params: contactParams,
  query: noQuery,
  body: z.object({
    contactName: requiredText(TextLimit.PERSON_NAME),
    phoneNumber: e164PhoneNumber,
    sosSharing: z.boolean(),
    voiceAuthorized: z.boolean(),
  }),
});
export type PutContactRequest = z.output<typeof putContactRequest>;

/** API-08 DELETE /contacts/{id} */
export const deleteContactRequest = z.object({
  params: contactParams,
  query: noQuery,
  body: z.unknown(),
});
export type DeleteContactRequest = z.output<typeof deleteContactRequest>;

/**
 * An invite code in the body. It is read without surrounding spaces and in capital letters,
 * since people type it from an SMS (DECISIONS A5.10). It never goes in the URL, which logs
 * may keep (D-031).
 */
const inviteCodeRequest = z.object({
  params: noParams,
  query: noQuery,
  body: z.object({
    inviteCode: z.string().trim().toUpperCase().regex(INVITE_CODE_PATTERN),
  }),
});

/** API-09 POST /invites/accept. */
export const acceptInviteRequest = inviteCodeRequest;
export type AcceptInviteRequest = z.output<typeof acceptInviteRequest>;

/** API-36 POST /invites/preview: whose invite a code is, before accepting it (D-031). */
export const previewInviteRequest = inviteCodeRequest;
export type PreviewInviteRequest = z.output<typeof previewInviteRequest>;
