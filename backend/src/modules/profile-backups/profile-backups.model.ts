/**
 * The optional learned-profile backup (SRS 4.4 LearnedProfile, FR-58). The phone encrypts
 * the profile with a key derived from the user's passphrase; the server never receives
 * the passphrase or the key, so it can't read the backup (BR-19, PRV-4).
 */
export interface ProfileBackup {
  /** The encrypted learned profile, exactly as the phone sent it. */
  readonly backupCiphertext: Buffer;
  /** Not secret: the phone needs it to derive the key from the passphrase again (A5.12). */
  readonly keyDerivationSalt: Buffer;
}

/** API-24's answer: when the server stored the backup. */
export interface SavedProfileBackup {
  readonly updatedAt: Date;
}
