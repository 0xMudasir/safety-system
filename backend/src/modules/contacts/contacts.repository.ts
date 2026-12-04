import { z } from 'zod';
import { requireRow, type QueryRunner } from '../../db/query-runner.ts';
import { sql } from '../../db/sql.ts';
import {
  ContactStatus,
  type ContactInput,
  type SosRecipient,
  type TrustedContact,
} from './contacts.model.ts';

const contactRow = z.object({
  id: z.string(),
  owner_user_id: z.string(),
  contact_user_id: z.string().nullable(),
  contact_name: z.string(),
  phone_number: z.string(),
  status: z.enum(ContactStatus),
  sos_sharing: z.boolean(),
  voice_authorized: z.boolean(),
  invite_code: z.string(),
  invited_at: z.date(),
  accepted_at: z.date().nullable(),
});

const idRow = z.object({ id: z.string() });

const sosRecipientRow = z.object({ id: z.string(), contact_user_id: z.string() });

const ownerUserIdRow = z.object({ owner_user_id: z.string() });

function toTrustedContact(row: z.output<typeof contactRow>): TrustedContact {
  return {
    id: row.id,
    ownerUserId: row.owner_user_id,
    contactUserId: row.contact_user_id,
    contactName: row.contact_name,
    phoneNumber: row.phone_number,
    status: row.status,
    sosSharing: row.sos_sharing,
    voiceAuthorized: row.voice_authorized,
    inviteCode: row.invite_code,
    invitedAt: row.invited_at,
    acceptedAt: row.accepted_at,
  };
}

/** SQL for the trusted_contacts table (SRS 4.4 TrustedContact). */
export class ContactsRepository {
  private readonly database: QueryRunner;

  constructor(database: QueryRunner) {
    this.database = database;
  }

  async findById(id: string): Promise<TrustedContact | undefined> {
    const row = await this.database.one(
      sql`SELECT * FROM trusted_contacts WHERE id = ${id}`,
      contactRow,
    );
    return row && toTrustedContact(row);
  }

  async findByInviteCode(inviteCode: string): Promise<TrustedContact | undefined> {
    const row = await this.database.one(
      sql`SELECT * FROM trusted_contacts WHERE invite_code = ${inviteCode}`,
      contactRow,
    );
    return row && toTrustedContact(row);
  }

  /** The owner's contacts, oldest invite first. */
  async listByOwner(ownerUserId: string): Promise<TrustedContact[]> {
    const rows = await this.database.many(
      sql`
        SELECT * FROM trusted_contacts
        WHERE owner_user_id = ${ownerUserId}
        ORDER BY invited_at, id
      `,
      contactRow,
    );
    return rows.map(toTrustedContact);
  }

  /** The ID of the owner's contact with this phone number, if there is one. */
  async findIdByPhoneNumber(ownerUserId: string, phoneNumber: string): Promise<string | undefined> {
    const row = await this.database.one(
      sql`
        SELECT id FROM trusted_contacts
        WHERE owner_user_id = ${ownerUserId} AND phone_number = ${phoneNumber}
      `,
      idRow,
    );
    return row?.id;
  }

  /** The owner's active contacts selected for SOS sharing, in the order they were added (BR-6). */
  async listSosRecipients(ownerUserId: string): Promise<SosRecipient[]> {
    const rows = await this.database.many(
      sql`
        SELECT id, contact_user_id FROM trusted_contacts
        WHERE owner_user_id = ${ownerUserId}
          AND status = ${ContactStatus.ACTIVE}
          AND sos_sharing
        ORDER BY invited_at, id
      `,
      sosRecipientRow,
    );
    return rows.map((row) => ({ contactId: row.id, contactUserId: row.contact_user_id }));
  }

  /** The users who have this account as an active contact with SOS sharing on (BR-7). */
  async listSosSenderUserIds(contactUserId: string): Promise<string[]> {
    const rows = await this.database.many(
      sql`
        SELECT owner_user_id FROM trusted_contacts
        WHERE contact_user_id = ${contactUserId}
          AND status = ${ContactStatus.ACTIVE}
          AND sos_sharing
      `,
      ownerUserIdRow,
    );
    return rows.map((row) => row.owner_user_id);
  }

  /** True when this account is the owner's active contact authorized for SOS voice (FR-30). */
  async isVoiceAuthorized(ownerUserId: string, contactUserId: string): Promise<boolean> {
    const row = await this.database.one(
      sql`
        SELECT id FROM trusted_contacts
        WHERE owner_user_id = ${ownerUserId}
          AND contact_user_id = ${contactUserId}
          AND status = ${ContactStatus.ACTIVE}
          AND voice_authorized
      `,
      idRow,
    );
    return row !== undefined;
  }

  /** IDs of the links in which this account is someone's trusted contact. */
  async listLinkIdsForContact(contactUserId: string): Promise<string[]> {
    const rows = await this.database.many(
      sql`SELECT id FROM trusted_contacts WHERE contact_user_id = ${contactUserId}`,
      idRow,
    );
    return rows.map((row) => row.id);
  }

  /** A new, pending contact with its invite code; invited now. */
  async create(
    ownerUserId: string,
    id: string,
    input: ContactInput,
    inviteCode: string,
  ): Promise<TrustedContact> {
    const row = await this.database.one(
      sql`
        INSERT INTO trusted_contacts (
          id, owner_user_id, contact_name, phone_number, status, sos_sharing, voice_authorized,
          invite_code, invited_at
        ) VALUES (
          ${id}, ${ownerUserId}, ${input.contactName}, ${input.phoneNumber},
          ${ContactStatus.INVITE_PENDING}, ${input.sosSharing}, ${input.voiceAuthorized},
          ${inviteCode}, now()
        )
        RETURNING *
      `,
      contactRow,
    );
    return toTrustedContact(requireRow(row, 'Creating the contact'));
  }

  /** Changes the owner's settings; the status and invite stay as they are. */
  async update(id: string, input: ContactInput): Promise<TrustedContact> {
    const row = await this.database.one(
      sql`
        UPDATE trusted_contacts SET
          contact_name = ${input.contactName},
          phone_number = ${input.phoneNumber},
          sos_sharing = ${input.sosSharing},
          voice_authorized = ${input.voiceAuthorized}
        WHERE id = ${id}
        RETURNING *
      `,
      contactRow,
    );
    return toTrustedContact(requireRow(row, 'Updating the contact'));
  }

  async delete(id: string): Promise<void> {
    await this.database.execute(sql`DELETE FROM trusted_contacts WHERE id = ${id}`);
  }

  /**
   * Links the contact's account and makes the contact active (BR-18). Only an unused
   * invite changes, so two people can't both accept it; undefined means it was used.
   */
  async markAccepted(id: string, contactUserId: string): Promise<TrustedContact | undefined> {
    const row = await this.database.one(
      sql`
        UPDATE trusted_contacts SET
          contact_user_id = ${contactUserId},
          status = ${ContactStatus.ACTIVE},
          accepted_at = now()
        WHERE id = ${id} AND contact_user_id IS NULL
        RETURNING *
      `,
      contactRow,
    );
    return row && toTrustedContact(row);
  }
}
