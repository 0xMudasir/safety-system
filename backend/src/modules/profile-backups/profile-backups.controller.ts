import type { Request, Response } from 'express';
import { getSignedInUser } from '../../core/auth/signed-in-user.ts';
import { HttpStatus } from '../../core/http/http-status.ts';
import type { ValidatedHandler } from '../../core/http/validate-request.ts';
import type { PutProfileBackupRequest } from './profile-backups.schemas.ts';
import type { ProfileBackupsService } from './profile-backups.service.ts';

/** Every endpoint acts on the signed-in user's own backup: the account comes from the token. */
export class ProfileBackupsController {
  private readonly profileBackupsService: ProfileBackupsService;

  constructor(profileBackupsService: ProfileBackupsService) {
    this.profileBackupsService = profileBackupsService;
  }

  /** API-24 PUT /me/profile-backup → 200 {updatedAt} */
  putProfileBackup: ValidatedHandler<PutProfileBackupRequest> = async (
    { body },
    request,
    response,
  ) => {
    const saved = await this.profileBackupsService.save(getSignedInUser(request).id, body);
    response.status(HttpStatus.OK).json(saved);
  };

  /** API-25 GET /me/profile-backup → 200 {backupCiphertext, keyDerivationSalt}, in base64 */
  getProfileBackup = async (request: Request, response: Response): Promise<void> => {
    const backup = await this.profileBackupsService.get(getSignedInUser(request).id);
    response.status(HttpStatus.OK).json({
      backupCiphertext: backup.backupCiphertext.toString('base64'),
      keyDerivationSalt: backup.keyDerivationSalt.toString('base64'),
    });
  };

  /** API-26 DELETE /me/profile-backup → 204 */
  deleteProfileBackup = async (request: Request, response: Response): Promise<void> => {
    await this.profileBackupsService.delete(getSignedInUser(request).id);
    response.status(HttpStatus.NO_CONTENT).end();
  };
}
