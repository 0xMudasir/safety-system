import { AppError } from '../../core/errors/app-error.ts';
import { ErrorCode } from '../../core/errors/error-code.ts';
import { ErrorMessage } from '../../core/errors/error-message.ts';
import type { ProfileBackup, SavedProfileBackup } from './profile-backups.model.ts';
import type { ProfileBackupsRepository } from './profile-backups.repository.ts';

/**
 * Business rules of the learned-profile backup (FR-58, BR-19; API-24 to API-26). The
 * server only keeps what the phone encrypted; it never sees the passphrase or the key.
 */
export class ProfileBackupsService {
  private readonly repository: ProfileBackupsRepository;

  constructor(repository: ProfileBackupsRepository) {
    this.repository = repository;
  }

  /** API-24: stores the backup only while the user's consent has backup on (403). */
  async save(userId: string, backup: ProfileBackup): Promise<SavedProfileBackup> {
    const saved = await this.repository.saveIfBackupOn(userId, backup);
    if (saved === undefined) {
      throw new AppError(ErrorCode.FORBIDDEN, ErrorMessage.PROFILE_BACKUP_TURNED_OFF);
    }
    return saved;
  }

  /** API-25: the backup to restore on a new phone (404 when there is none). */
  async get(userId: string): Promise<ProfileBackup> {
    const backup = await this.repository.find(userId);
    if (backup === undefined) {
      throw new AppError(ErrorCode.NOT_FOUND, ErrorMessage.PROFILE_BACKUP_NOT_FOUND);
    }
    return backup;
  }

  /** API-26: deletes the server copy; the app calls it when backup is turned off (FR-57). */
  delete(userId: string): Promise<void> {
    return this.repository.delete(userId);
  }
}
