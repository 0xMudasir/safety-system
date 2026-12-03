-- Up Migration

-- The optional learned-profile backup (SRS 4.4 LearnedProfile, FR-58, BR-19). It is
-- encrypted on the phone with a key derived from the user's passphrase; the server
-- never receives the passphrase or the key, so it cannot decrypt the backup.
CREATE TABLE learned_profile_backups (
  user_id             text        PRIMARY KEY REFERENCES users (id) ON DELETE CASCADE,
  backup_ciphertext   bytea       NOT NULL,
  key_derivation_salt bytea       NOT NULL,
  updated_at          timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT learned_profile_backups_ciphertext_not_empty
    CHECK (octet_length(backup_ciphertext) > 0),
  CONSTRAINT learned_profile_backups_salt_not_empty CHECK (octet_length(key_derivation_salt) > 0)
);

-- Down Migration

DROP TABLE learned_profile_backups;
