import { z } from 'zod';
import { PROFILE_BACKUP_BYTE_RANGES } from '../../config/constants.ts';
import { noParams, noQuery } from '../../core/validation/request-fields.ts';

/** Base64 text (with padding), read as bytes; the decoded size must be within `range`. */
function base64Bytes(range: { readonly min: number; readonly max: number }) {
  return z
    .base64()
    .transform((value) => Buffer.from(value, 'base64'))
    .refine((bytes) => bytes.length >= range.min && bytes.length <= range.max);
}

/**
 * API-24 PUT /me/profile-backup (FR-58, BR-19). Only the encrypted profile and its salt
 * are read; anything else in the body, such as a passphrase sent by mistake, is dropped.
 */
export const putProfileBackupRequest = z.object({
  params: noParams,
  query: noQuery,
  body: z.object({
    backupCiphertext: base64Bytes(PROFILE_BACKUP_BYTE_RANGES.backupCiphertext),
    keyDerivationSalt: base64Bytes(PROFILE_BACKUP_BYTE_RANGES.keyDerivationSalt),
  }),
});
export type PutProfileBackupRequest = z.output<typeof putProfileBackupRequest>;
