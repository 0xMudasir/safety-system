import { z } from 'zod';
import type { QueryRunner } from '../../db/query-runner.ts';
import { sql } from '../../db/sql.ts';
import type { ProfileBackup, SavedProfileBackup } from './profile-backups.model.ts';

const backupRow = z.object({
  backup_ciphertext: z.instanceof(Buffer),
  key_derivation_salt: z.instanceof(Buffer),
});

const savedRow = z.object({ updated_at: z.date() });

/** SQL for the learned_profile_backups table (SRS 4.4 LearnedProfile, BR-19). */
export class ProfileBackupsRepository {
  private readonly database: QueryRunner;

  constructor(database: QueryRunner) {
    this.database = database;
  }

  /**
   * Stores the backup, replacing the previous one, if the user's consent has backup on;
   * undefined when it is off or not recorded yet. The consent is read in the same
   * statement and stays locked until the backup is stored, so turning backup off waits
   * for an upload in progress, and no upload lands after it (BR-19).
   */
  async saveIfBackupOn(
    userId: string,
    backup: ProfileBackup,
  ): Promise<SavedProfileBackup | undefined> {
    const row = await this.database.one(
      sql`
        INSERT INTO learned_profile_backups (user_id, backup_ciphertext, key_derivation_salt)
        SELECT user_id, ${backup.backupCiphertext}, ${backup.keyDerivationSalt}
          FROM consents
         WHERE user_id = ${userId} AND profile_backup_enabled
           FOR SHARE
        ON CONFLICT (user_id) DO UPDATE SET
          backup_ciphertext = EXCLUDED.backup_ciphertext,
          key_derivation_salt = EXCLUDED.key_derivation_salt,
          updated_at = now()
        RETURNING updated_at
      `,
      savedRow,
    );
    return row && { updatedAt: row.updated_at };
  }

  /** The user's backup, or undefined if the server has none. */
  async find(userId: string): Promise<ProfileBackup | undefined> {
    const row = await this.database.one(
      sql`
        SELECT backup_ciphertext, key_derivation_salt
          FROM learned_profile_backups
         WHERE user_id = ${userId}
      `,
      backupRow,
    );
    return (
      row && { backupCiphertext: row.backup_ciphertext, keyDerivationSalt: row.key_derivation_salt }
    );
  }

  /** Deletes the user's backup, if there is one. */
  async delete(userId: string): Promise<void> {
    await this.database.execute(sql`DELETE FROM learned_profile_backups WHERE user_id = ${userId}`);
  }
}
