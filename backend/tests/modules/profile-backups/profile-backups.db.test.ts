import { randomBytes } from 'node:crypto';
import { describe, expect, it } from 'vitest';
import { sql } from '../../../src/db/sql.ts';
import { ProfileBackupsRepository } from '../../../src/modules/profile-backups/profile-backups.repository.ts';
import { UsersRepository } from '../../../src/modules/users/users.repository.ts';
import { insertConsent, insertUser, STARTED_AT } from '../../support/database/fixtures.ts';
import { PostgresErrorCode, useTestDatabase } from '../../support/database/use-test-database.ts';

const database = useTestDatabase();

const BACKUP = { backupCiphertext: randomBytes(64), keyDerivationSalt: randomBytes(16) };

describe('ProfileBackupsRepository.saveIfBackupOn (BR-19)', () => {
  it('BR-19 turning backup off waits for an upload in progress, so no upload is stored after it', async () => {
    const user = await insertUser(database);
    await insertConsent(database, user.id, { profile_backup_enabled: true });

    await database.transaction(async (upload) => {
      expect(await new ProfileBackupsRepository(upload).saveIfBackupOn(user.id, BACKUP)).toEqual({
        updatedAt: expect.any(Date) as unknown,
      });

      const turnOff = database.transaction(async (consent) => {
        await consent.execute(sql`SET LOCAL lock_timeout = '200ms'`);
        await new UsersRepository(consent).saveConsent(user.id, {
          onboardingConfirmedAt: STARTED_AT,
          profileBackupEnabled: false,
        });
      });

      await expect(turnOff).rejects.toMatchObject({ code: PostgresErrorCode.LOCK_NOT_AVAILABLE });
    });
  });
});
