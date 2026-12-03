-- Up Migration

-- The link between a safety user (owner) and one trusted contact (SRS 4.4 TrustedContact,
-- FR-52, BR-18). The contact becomes active only after accepting the invite, which sets
-- contact_user_id and accepted_at. Invite codes follow DECISIONS A5.10: 8 characters,
-- capital letters and digits without the look-alikes 0/O and 1/I, single use.
CREATE TABLE trusted_contacts (
  id               uuid        PRIMARY KEY,
  owner_user_id    text        NOT NULL REFERENCES users (id) ON DELETE CASCADE,
  contact_user_id  text        REFERENCES users (id) ON DELETE CASCADE,
  contact_name     text        NOT NULL,
  phone_number     text        NOT NULL,
  status           text        NOT NULL,
  sos_sharing      boolean     NOT NULL,
  voice_authorized boolean     NOT NULL,
  invite_code      text        NOT NULL,
  invited_at       timestamptz NOT NULL,
  accepted_at      timestamptz,
  CONSTRAINT trusted_contacts_contact_name_not_blank CHECK (contact_name ~ '[^[:space:]]'),
  CONSTRAINT trusted_contacts_phone_number_e164 CHECK (phone_number ~ '^\+[1-9][0-9]{1,14}$'),
  CONSTRAINT trusted_contacts_status_check
    CHECK (status IN ('invite_pending', 'invite_failed', 'active')),
  CONSTRAINT trusted_contacts_invite_code_format CHECK (invite_code ~ '^[A-HJ-NP-Z2-9]{8}$'),
  CONSTRAINT trusted_contacts_contact_is_not_owner CHECK (contact_user_id <> owner_user_id),
  CONSTRAINT trusted_contacts_active_when_accepted
    CHECK ((status = 'active') = (contact_user_id IS NOT NULL)),
  CONSTRAINT trusted_contacts_accepted_at_when_accepted
    CHECK ((contact_user_id IS NULL) = (accepted_at IS NULL)),
  CONSTRAINT trusted_contacts_owner_phone_number_unique UNIQUE (owner_user_id, phone_number),
  CONSTRAINT trusted_contacts_invite_code_unique UNIQUE (invite_code)
);

-- owner_user_id is covered by the leading column of trusted_contacts_owner_phone_number_unique.
CREATE INDEX trusted_contacts_contact_user_id_index ON trusted_contacts (contact_user_id);

-- Down Migration

DROP TABLE trusted_contacts;
