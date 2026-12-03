import { describe, expect, it } from 'vitest';
import {
  e164PhoneNumber,
  integerInRange,
  requiredText,
  utcTimestamp,
} from '../../../src/core/validation/request-fields.ts';

describe('Shared request fields (SRS 4.6 Input Validation)', () => {
  it.each(['+923001234567', '+14155552671', '+441'])('accepts the E.164 number %s', (value) => {
    expect(e164PhoneNumber.safeParse(value).success).toBe(true);
  });

  it.each([
    '03001234567',
    '+0300123456',
    '+92 300 1234567',
    '+92-300-1234567',
    '+1234567890123456',
  ])('rejects %s, which is not E.164', (value) => {
    expect(e164PhoneNumber.safeParse(value).success).toBe(false);
  });

  it('reads an ISO 8601 UTC timestamp as a Date', () => {
    expect(utcTimestamp.parse('2026-12-03T10:00:00Z')).toEqual(new Date('2026-12-03T10:00:00Z'));
  });

  it.each(['2026-12-03T15:00:00+05:00', '2026-12-03 10:00:00', '2026-12-03', 'not a time'])(
    'rejects %s, which is not an ISO 8601 UTC timestamp',
    (value) => {
      expect(utcTimestamp.safeParse(value).success).toBe(false);
    },
  );

  it('trims text and refuses blank or overlong text', () => {
    const name = requiredText(5);

    expect(name.parse('  Ali  ')).toBe('Ali');
    expect(name.safeParse('   ').success).toBe(false);
    expect(name.safeParse('Ayesha').success).toBe(false);
  });

  it('accepts whole numbers within the range, ends included', () => {
    const percent = integerInRange({ min: 5, max: 50 });

    expect([5, 50].map((value) => percent.safeParse(value).success)).toEqual([true, true]);
    expect([4, 51, 10.5].map((value) => percent.safeParse(value).success)).toEqual([
      false,
      false,
      false,
    ]);
  });
});
