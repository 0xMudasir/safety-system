/**
 * SRS 4.4 TrustedContact.status. Only the phone knows whether the invite SMS was sent, so
 * the server keeps invite_pending until the contact accepts (BR-18).
 */
export const ContactStatus = {
  INVITE_PENDING: 'invite_pending',
  INVITE_FAILED: 'invite_failed',
  ACTIVE: 'active',
} as const;
export type ContactStatus = (typeof ContactStatus)[keyof typeof ContactStatus];

/** The owner's settings for one contact (API-07). */
export interface ContactInput {
  readonly contactName: string;
  readonly phoneNumber: string;
  /** Receives SOS alerts and location (BR-7). */
  readonly sosSharing: boolean;
  /** May join SOS voice sessions (FR-30). */
  readonly voiceAuthorized: boolean;
}

/** A trusted contact as stored (SRS 4.4 TrustedContact). */
export interface TrustedContact extends ContactInput {
  readonly id: string;
  readonly ownerUserId: string;
  /** Set when the contact accepts the invite. */
  readonly contactUserId: string | null;
  readonly status: ContactStatus;
  readonly inviteCode: string;
  readonly invitedAt: Date;
  readonly acceptedAt: Date | null;
}

/** An active contact selected for SOS sharing: told about the owner's emergencies (BR-6). */
export interface SosRecipient {
  readonly contactId: string;
  readonly contactUserId: string;
}

/** API-06: a contact as the owner's list shows it. */
export interface ContactSummary extends ContactInput {
  readonly id: string;
  readonly status: ContactStatus;
}

/** API-07: the summary, plus the invite code for as long as the invite is open. */
export interface SavedContact extends ContactSummary {
  readonly inviteCode?: string;
}

/** API-36: whose invite a code is, shown before the invited person accepts it (D-031). */
export interface InvitePreview {
  readonly ownerName: string;
}

/** API-09: the new link, as the contact who accepted sees it. */
export interface AcceptedInvite {
  readonly id: string;
  readonly ownerName: string;
  readonly status: ContactStatus;
  readonly acceptedAt: Date;
}
