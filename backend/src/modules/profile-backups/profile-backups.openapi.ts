import { z } from 'zod';
import { ApiRoute } from '../../config/constants.ts';
import { HttpStatus } from '../../core/http/http-status.ts';
import { ApiAccess, HttpMethod, type ApiOperation } from '../../core/openapi/api-operation.ts';
import { timestampResponse } from '../../core/openapi/response-fields.ts';
import { putProfileBackupRequest } from './profile-backups.schemas.ts';

const TAG = 'Profile backup';

/** API-24 to API-26 (MNT-3). */
export const profileBackupsOperations: readonly ApiOperation[] = [
  {
    id: 'API-24',
    method: HttpMethod.PUT,
    path: ApiRoute.ME_PROFILE_BACKUP,
    summary: 'Store the learned-profile backup the phone encrypted',
    tag: TAG,
    access: ApiAccess.USER,
    request: putProfileBackupRequest,
    success: {
      status: HttpStatus.OK,
      description: 'Stored. 403 while backup is turned off.',
      body: z.strictObject({ updatedAt: timestampResponse }),
    },
  },
  {
    id: 'API-25',
    method: HttpMethod.GET,
    path: ApiRoute.ME_PROFILE_BACKUP,
    summary: 'Get the learned-profile backup',
    tag: TAG,
    access: ApiAccess.USER,
    success: {
      status: HttpStatus.OK,
      description: 'The backup, in base64, exactly as uploaded.',
      body: z.strictObject({ backupCiphertext: z.base64(), keyDerivationSalt: z.base64() }),
    },
    errors: [HttpStatus.NOT_FOUND],
  },
  {
    id: 'API-26',
    method: HttpMethod.DELETE,
    path: ApiRoute.ME_PROFILE_BACKUP,
    summary: 'Delete the learned-profile backup',
    tag: TAG,
    access: ApiAccess.USER,
    success: { status: HttpStatus.NO_CONTENT, description: 'Deleted, or there was none.' },
  },
];
