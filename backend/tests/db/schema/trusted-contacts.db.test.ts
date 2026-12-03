import { describe, expect, it } from 'vitest';
import {
  insertActiveTrustedContact,
  insertTrustedContact,
  insertUser,
  LATER,
  type TrustedContactRow,
} from '../../support/database/fixtures.ts';
import { PostgresErrorCode, useTestDatabase } from '../../support/database/use-test-database.ts';

describe('trusted_contacts table', () => {
  const database = useTestDatabase();

  it('FR-52 stores a pending invite and an accepted contact', async () => {
    const owner = await insertUser(database);

    await expect(insertTrustedContact(database, owner.id)).resolves.toBeDefined();
    await expect(insertActiveTrustedContact(database, owner.id)).resolves.toBeDefined();
  });

  it.each<[string, Partial<TrustedContactRow>, string]>([
    ['a blank contact name', { contact_name: ' ' }, 'trusted_contacts_contact_name_not_blank'],
    [
      'a phone number not in E.164 format',
      { phone_number: '0300-1234567' },
      'trusted_contacts_phone_number_e164',
    ],
    ['an unknown status', { status: 'declined' }, 'trusted_contacts_status_check'],
    [
      'an invite code that is too short',
      { invite_code: 'ABCD234' },
      'trusted_contacts_invite_code_format',
    ],
    [
      'an invite code with the look-alike letter O',
      { invite_code: 'ABCDO234' },
      'trusted_contacts_invite_code_format',
    ],
    [
      'an invite code with the look-alike digit 1',
      { invite_code: 'ABCD1234' },
      'trusted_contacts_invite_code_format',
    ],
    [
      'an invite code in lower case',
      { invite_code: 'abcd2345' },
      'trusted_contacts_invite_code_format',
    ],
    [
      'an active status before the invite is accepted',
      { status: 'active' },
      'trusted_contacts_active_when_accepted',
    ],
    [
      'an acceptance time without an accepting user',
      { accepted_at: LATER },
      'trusted_contacts_accepted_at_when_accepted',
    ],
  ])('FR-52 rejects %s', async (_description, overrides, constraint) => {
    const owner = await insertUser(database);

    await expect(insertTrustedContact(database, owner.id, overrides)).rejects.toMatchObject({
      code: PostgresErrorCode.CHECK_VIOLATION,
      constraint,
    });
  });

  it('BR-18 rejects a pending invite that already has an accepting user', async () => {
    const owner = await insertUser(database);
    const contactUser = await insertUser(database);

    const pendingWithUser = insertTrustedContact(database, owner.id, {
      contact_user_id: contactUser.id,
      accepted_at: LATER,
    });

    await expect(pendingWithUser).rejects.toMatchObject({
      code: PostgresErrorCode.CHECK_VIOLATION,
      constraint: 'trusted_contacts_active_when_accepted',
    });
  });

  it('FR-52 rejects a user as their own trusted contact', async () => {
    const owner = await insertUser(database);

    const selfLink = insertTrustedContact(database, owner.id, {
      contact_user_id: owner.id,
      status: 'active',
      accepted_at: LATER,
    });

    await expect(selfLink).rejects.toMatchObject({
      code: PostgresErrorCode.CHECK_VIOLATION,
      constraint: 'trusted_contacts_contact_is_not_owner',
    });
  });

  it('FR-52 rejects the same phone number twice for one owner, but allows it for another', async () => {
    const owner = await insertUser(database);
    const otherOwner = await insertUser(database);
    const contact = await insertTrustedContact(database, owner.id);

    await expect(
      insertTrustedContact(database, owner.id, { phone_number: contact.phone_number }),
    ).rejects.toMatchObject({
      code: PostgresErrorCode.UNIQUE_VIOLATION,
      constraint: 'trusted_contacts_owner_phone_number_unique',
    });
    await expect(
      insertTrustedContact(database, otherOwner.id, { phone_number: contact.phone_number }),
    ).resolves.toBeDefined();
  });

  it('API-09 keeps every invite code unique', async () => {
    const owner = await insertUser(database);
    const contact = await insertTrustedContact(database, owner.id);

    await expect(
      insertTrustedContact(database, owner.id, { invite_code: contact.invite_code }),
    ).rejects.toMatchObject({
      code: PostgresErrorCode.UNIQUE_VIOLATION,
      constraint: 'trusted_contacts_invite_code_unique',
    });
  });
});
