import { describe, expect, it } from 'vitest';
import { ConfigError, loadConfig } from '../../src/config/config.ts';

const VALID_ENVIRONMENT = {
  NODE_ENV: 'development',
  PORT: '3000',
  LOG_LEVEL: 'info',
  DATABASE_URL: 'postgres://safety_system:secret-password@127.0.0.1:5433/safety_system',
  FIREBASE_SERVICE_ACCOUNT_PATH: 'keys/project-firebase-adminsdk.json',
};

function configErrorMessage(environment: Record<string, string | undefined>): string {
  try {
    loadConfig(environment);
  } catch (error) {
    expect(error).toBeInstanceOf(ConfigError);
    return (error as ConfigError).message;
  }
  throw new Error('loadConfig accepted an invalid environment');
}

describe('loadConfig', () => {
  it('reads a valid environment into typed settings', () => {
    expect(loadConfig(VALID_ENVIRONMENT)).toEqual({
      nodeEnvironment: 'development',
      port: 3000,
      logLevel: 'info',
      databaseUrl: VALID_ENVIRONMENT.DATABASE_URL,
      firebaseServiceAccountPath: VALID_ENVIRONMENT.FIREBASE_SERVICE_ACCOUNT_PATH,
    });
  });

  it('fails fast and names every missing variable', () => {
    const message = configErrorMessage({});

    expect(message).toContain('NODE_ENV');
    expect(message).toContain('PORT');
    expect(message).toContain('LOG_LEVEL');
    expect(message).toContain('DATABASE_URL');
    expect(message).toContain('FIREBASE_SERVICE_ACCOUNT_PATH');
  });

  it.each([
    ['PORT', '0'],
    ['PORT', '65536'],
    ['PORT', 'not-a-port'],
    ['NODE_ENV', 'staging'],
    ['LOG_LEVEL', 'debug'],
    ['DATABASE_URL', 'mysql://safety_system:secret-password@127.0.0.1/safety_system'],
    ['DATABASE_URL', 'secret-password'],
    ['FIREBASE_SERVICE_ACCOUNT_PATH', '   '],
  ])('rejects %s=%s without repeating the value', (name, value) => {
    const message = configErrorMessage({ ...VALID_ENVIRONMENT, [name]: value });

    expect(message).toContain(name);
    expect(message).not.toContain(value);
  });

  it('accepts only the error, warn and info log levels (SRS 4.6)', () => {
    for (const level of ['error', 'warn', 'info']) {
      expect(loadConfig({ ...VALID_ENVIRONMENT, LOG_LEVEL: level }).logLevel).toBe(level);
    }
    for (const level of ['fatal', 'debug', 'trace']) {
      expect(() => loadConfig({ ...VALID_ENVIRONMENT, LOG_LEVEL: level })).toThrow(ConfigError);
    }
  });
});
