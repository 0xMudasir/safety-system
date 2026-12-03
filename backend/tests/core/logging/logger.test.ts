import { describe, expect, it } from 'vitest';
import { createLogger, LogLevel, type Logger } from '../../../src/core/logging/logger.ts';

interface CapturedLogger {
  readonly logger: Logger;
  readonly lines: () => Record<string, unknown>[];
}

function captureLogger(level: LogLevel): CapturedLogger {
  const output: string[] = [];
  const logger = createLogger(level, {
    write: (line: string) => {
      output.push(line);
    },
  });
  return {
    logger,
    lines: () => output.map((line) => JSON.parse(line) as Record<string, unknown>),
  };
}

describe('createLogger', () => {
  it('SEC-8 redacts tokens, passwords, passphrases and locations at the top level and one level down', () => {
    const { logger, lines } = captureLogger(LogLevel.INFO);

    logger.info('Sensitive fields', {
      token: 'id-token-value',
      password: 'password-value',
      request: {
        authorization: 'Bearer token-value',
        passphrase: 'passphrase-value',
        latitude: 33.6844,
        longitude: 73.0479,
      },
    });

    const written = JSON.stringify(lines());
    for (const secret of [
      'id-token-value',
      'password-value',
      'token-value',
      'passphrase-value',
      '33.6844',
      '73.0479',
    ]) {
      expect(written).not.toContain(secret);
    }
    expect(written).toContain('[REDACTED]');
  });

  it('SED-18 logs only the name, message and stack of an error', () => {
    const { logger, lines } = captureLogger(LogLevel.ERROR);
    const databaseError = Object.assign(new Error('duplicate key'), {
      detail: 'Key (phone)=(+923001234567) already exists.',
    });

    logger.error('Query failed', { err: databaseError });

    const [entry] = lines();
    expect(entry?.err).toEqual({
      type: 'Error',
      message: 'duplicate key',
      stack: expect.any(String) as string,
    });
    expect(JSON.stringify(entry)).not.toContain('+923001234567');
  });

  it('writes the level name and an ISO 8601 UTC timestamp (SRS 4.6)', () => {
    const { logger, lines } = captureLogger(LogLevel.INFO);

    logger.warn('Retry scheduled');

    const [entry] = lines();
    expect(entry?.level).toBe('warn');
    expect(entry?.msg).toBe('Retry scheduled');
    expect(entry?.time).toMatch(/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}\.\d{3}Z$/);
  });

  it('drops entries below the configured level', () => {
    const { logger, lines } = captureLogger(LogLevel.WARN);

    logger.info('Not written');
    logger.warn('Written');
    logger.error('Written too');

    expect(lines().map((entry) => entry.level)).toEqual(['warn', 'error']);
  });
});
