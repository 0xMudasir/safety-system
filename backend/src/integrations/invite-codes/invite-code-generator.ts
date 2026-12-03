import { randomInt } from 'node:crypto';
import { INVITE_CODE_ALPHABET, INVITE_CODE_LENGTH } from '../../config/constants.ts';

/** Creates invite codes (DECISIONS A5.10). Tests can supply fixed codes. */
export interface InviteCodeGenerator {
  next(): string;
}

/**
 * Random codes from a cryptographically secure source, so a code can't be guessed. With
 * 32^8 (about 10^12) possible codes a clash is very unlikely; if one happens, the unique
 * constraint refuses it and the phone's sync retry gets a fresh code.
 */
export class RandomInviteCodeGenerator implements InviteCodeGenerator {
  next(): string {
    return Array.from({ length: INVITE_CODE_LENGTH }, () =>
      INVITE_CODE_ALPHABET.charAt(randomInt(INVITE_CODE_ALPHABET.length)),
    ).join('');
  }
}
