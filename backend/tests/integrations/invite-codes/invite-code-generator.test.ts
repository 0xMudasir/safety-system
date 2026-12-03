import { describe, expect, it } from 'vitest';
import { INVITE_CODE_ALPHABET, INVITE_CODE_PATTERN } from '../../../src/config/constants.ts';
import { RandomInviteCodeGenerator } from '../../../src/integrations/invite-codes/invite-code-generator.ts';

describe('RandomInviteCodeGenerator (DECISIONS A5.10)', () => {
  const generator = new RandomInviteCodeGenerator();
  const codes = Array.from({ length: 500 }, () => generator.next());

  it('A5.10 makes 8-character codes from the allowed letters and digits', () => {
    for (const code of codes) {
      expect(code).toMatch(INVITE_CODE_PATTERN);
    }
  });

  it('A5.10 never uses the look-alike characters 0, O, 1 or I', () => {
    expect(INVITE_CODE_ALPHABET).not.toMatch(/[0O1I]/);
    expect(codes.join('')).not.toMatch(/[0O1I]/);
  });

  it('A5.10 makes a different code each time', () => {
    expect(new Set(codes).size).toBe(codes.length);
  });
});
