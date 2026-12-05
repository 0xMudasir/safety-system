import { describe, expect, it } from 'vitest';
import { SystemDefaultsRepository } from '../../../src/modules/system-defaults/system-defaults.repository.ts';
import { SystemDefaultsService } from '../../../src/modules/system-defaults/system-defaults.service.ts';
import { UsersRepository } from '../../../src/modules/users/users.repository.ts';
import { UsersService } from '../../../src/modules/users/users.service.ts';
import { insertUser } from '../../support/database/fixtures.ts';
import { RecordingSignInAccounts } from '../../support/recording-sign-in-accounts.ts';
import { useTestDatabase } from '../../support/database/use-test-database.ts';

const database = useTestDatabase();
const signInAccounts = new RecordingSignInAccounts();
const service = new UsersService(
  new UsersRepository(database),
  new SystemDefaultsService(new SystemDefaultsRepository(database)),
  signInAccounts,
);

describe('UsersService.isSuspended (API-28)', () => {
  it('API-28 reports a suspended account', async () => {
    const user = await insertUser(database, { account_status: 'suspended' });

    expect(await service.isSuspended(user.id)).toBe(true);
  });

  it('API-28 reports an active account as not suspended', async () => {
    const user = await insertUser(database);

    expect(await service.isSuspended(user.id)).toBe(false);
  });

  it('API-03 treats a user who has not registered a profile yet as not suspended', async () => {
    expect(await service.isSuspended('firebase-uid-not-registered')).toBe(false);
  });
});
