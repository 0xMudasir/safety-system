import { assertOwnedBy } from '../../core/auth/ownership.ts';
import { AppError } from '../../core/errors/app-error.ts';
import { ErrorCode } from '../../core/errors/error-code.ts';
import { ErrorMessage } from '../../core/errors/error-message.ts';
import type { InviteCodeGenerator } from '../../integrations/invite-codes/invite-code-generator.ts';
import type { Profile } from '../users/users.model.ts';
import type { UsersService } from '../users/users.service.ts';
import {
  type AcceptedInvite,
  type ContactInput,
  type ContactSummary,
  type InvitePreview,
  type SavedContact,
  type SosRecipient,
  type TrustedContact,
} from './contacts.model.ts';
import type { ContactsRepository } from './contacts.repository.ts';

function toSummary(contact: TrustedContact): ContactSummary {
  return {
    id: contact.id,
    contactName: contact.contactName,
    phoneNumber: contact.phoneNumber,
    status: contact.status,
    sosSharing: contact.sosSharing,
    voiceAuthorized: contact.voiceAuthorized,
  };
}

/**
 * The invite code goes back to the owner for as long as the invite is open, so a repeated
 * PUT (BR-13) or a resend (FR-52) always has it. Once used, it is never shown again.
 */
function toSavedContact(contact: TrustedContact): SavedContact {
  return contact.contactUserId === null
    ? { ...toSummary(contact), inviteCode: contact.inviteCode }
    : toSummary(contact);
}

function toAcceptedInvite(contact: TrustedContact, owner: Profile): AcceptedInvite {
  if (contact.acceptedAt === null) {
    throw new Error('An accepted contact has no acceptance time');
  }
  return {
    id: contact.id,
    ownerName: owner.name,
    status: contact.status,
    acceptedAt: contact.acceptedAt,
  };
}

/** Trusted contacts and invites (FR-26, FR-30, FR-52, BR-17, BR-18, UC-13). */
export class ContactsService {
  private readonly repository: ContactsRepository;
  private readonly usersService: UsersService;
  private readonly inviteCodes: InviteCodeGenerator;

  constructor(
    repository: ContactsRepository,
    usersService: UsersService,
    inviteCodes: InviteCodeGenerator,
  ) {
    this.repository = repository;
    this.usersService = usersService;
    this.inviteCodes = inviteCodes;
  }

  /** API-06: the signed-in user's own contacts only (BR-11). */
  async listContacts(ownerUserId: string): Promise<ContactSummary[]> {
    return (await this.repository.listByOwner(ownerUserId)).map(toSummary);
  }

  /**
   * API-07: adds the contact with a new single-use invite code, or edits the owner's
   * settings. Refuses another user's contact (403), the owner's own number (400) and a
   * number already among the owner's contacts (409), as FR-52 requires.
   */
  async saveContact(
    ownerUserId: string,
    contactId: string,
    input: ContactInput,
  ): Promise<SavedContact> {
    const owner = await this.usersService.requireProfile(ownerUserId);
    const existing = await this.repository.findById(contactId);
    if (existing !== undefined) {
      assertOwnedBy(existing.ownerUserId, ownerUserId);
    }
    if (input.phoneNumber === owner.phoneNumber) {
      throw new AppError(ErrorCode.VALIDATION_FAILED, ErrorMessage.CONTACT_IS_OWN_NUMBER);
    }
    const sameNumberId = await this.repository.findIdByPhoneNumber(ownerUserId, input.phoneNumber);
    if (sameNumberId !== undefined && sameNumberId !== contactId) {
      throw new AppError(ErrorCode.CONFLICT, ErrorMessage.CONTACT_ALREADY_ADDED);
    }

    const saved =
      existing === undefined
        ? await this.repository.create(ownerUserId, contactId, input, this.inviteCodes.next())
        : await this.repository.update(contactId, input);
    return toSavedContact(saved);
  }

  /** API-08: the removed contact gets nothing more from the owner (FR-52). */
  async removeContact(ownerUserId: string, contactId: string): Promise<void> {
    await this.requireOwnContact(ownerUserId, contactId);
    await this.repository.delete(contactId);
  }

  /** The owner's contact: 404 if there is no such contact, 403 if it is another user's. */
  async requireOwnContact(ownerUserId: string, contactId: string): Promise<TrustedContact> {
    const contact = await this.repository.findById(contactId);
    if (contact === undefined) {
      throw new AppError(ErrorCode.NOT_FOUND, ErrorMessage.CONTACT_NOT_FOUND);
    }
    assertOwnedBy(contact.ownerUserId, ownerUserId);
    return contact;
  }

  /** The owner of a stored contact, or undefined if the server doesn't have it. */
  async findOwnerId(contactId: string): Promise<string | undefined> {
    return (await this.repository.findById(contactId))?.ownerUserId;
  }

  /** Contacts to tell during or after an emergency: active, with SOS sharing on (BR-6, BR-7). */
  listSosRecipients(ownerUserId: string): Promise<SosRecipient[]> {
    return this.repository.listSosRecipients(ownerUserId);
  }

  /** The users whose emergencies this account may see (API-21, BR-7). */
  listSosSenderUserIds(contactUserId: string): Promise<string[]> {
    return this.repository.listSosSenderUserIds(contactUserId);
  }

  /** True when this account may join the owner's SOS voice sessions (FR-30, FR-31). */
  isVoiceAuthorized(ownerUserId: string, contactUserId: string): Promise<boolean> {
    return this.repository.isVoiceAuthorized(ownerUserId, contactUserId);
  }

  /** The links in which this account is someone's trusted contact (API-17). */
  listLinkIdsForContact(contactUserId: string): Promise<string[]> {
    return this.repository.listLinkIdsForContact(contactUserId);
  }

  /**
   * API-09: the invited person accepts, and only then becomes an active contact (BR-18).
   * A code is single use (A5.10); accepting one's own invite again simply succeeds.
   */
  async acceptInvite(contactUserId: string, inviteCode: string): Promise<AcceptedInvite> {
    const contact = await this.findInviteFor(contactUserId, inviteCode);
    const accepted =
      contact.contactUserId === contactUserId
        ? contact
        : await this.repository.markAccepted(contact.id, contactUserId);
    if (accepted?.contactUserId !== contactUserId) {
      throw new AppError(ErrorCode.CONFLICT, ErrorMessage.INVITE_ALREADY_USED);
    }
    return toAcceptedInvite(accepted, await this.ownerOf(accepted));
  }

  /**
   * API-36: whose invite the code is, so the invited person knows whom they agree to help
   * before accepting (BR-18, D-031). Refused as accepting it would be; the person who already
   * accepted it may look again.
   */
  async previewInvite(contactUserId: string, inviteCode: string): Promise<InvitePreview> {
    const contact = await this.findInviteFor(contactUserId, inviteCode);
    if (contact.contactUserId !== null && contact.contactUserId !== contactUserId) {
      throw new AppError(ErrorCode.CONFLICT, ErrorMessage.INVITE_ALREADY_USED);
    }
    return { ownerName: (await this.ownerOf(contact)).name };
  }

  /** The contact with [inviteCode], when [contactUserId] may accept it. */
  private async findInviteFor(contactUserId: string, inviteCode: string): Promise<TrustedContact> {
    // Contacts belong to a registered profile, on both sides of the link.
    await this.usersService.requireProfile(contactUserId);
    const contact = await this.repository.findByInviteCode(inviteCode);
    if (contact === undefined) {
      throw new AppError(ErrorCode.NOT_FOUND, ErrorMessage.INVITE_NOT_FOUND);
    }
    if (contact.ownerUserId === contactUserId) {
      throw new AppError(ErrorCode.VALIDATION_FAILED, ErrorMessage.OWN_INVITE);
    }
    return contact;
  }

  private async ownerOf(contact: TrustedContact): Promise<Profile> {
    const owner = await this.usersService.findProfile(contact.ownerUserId);
    if (owner === undefined) {
      throw new Error('A trusted contact has no owner profile');
    }
    return owner;
  }
}
