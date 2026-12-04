import { describe, expect, it } from 'vitest';
import { ConfigError, loadConfig } from '../../src/config/config.ts';

const VALID_ENVIRONMENT = {
  NODE_ENV: 'development',
  PORT: '3000',
  LOG_LEVEL: 'info',
  DATABASE_URL: 'postgres://safety_system:secret-password@127.0.0.1:5433/safety_system',
  FIREBASE_SERVICE_ACCOUNT_PATH: 'keys/project-firebase-adminsdk.json',
  TURN_SHARED_SECRET: '0123456789abcdef0123456789abcdef',
  TURN_URLS: 'turn:203.0.113.5:3478?transport=udp, turns:turn.example.com:5349',
  ADMIN_DASHBOARD_ORIGIN: 'https://admin.example.com',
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
      turn: {
        sharedSecret: VALID_ENVIRONMENT.TURN_SHARED_SECRET,
        urls: ['turn:203.0.113.5:3478?transport=udp', 'turns:turn.example.com:5349'],
      },
      adminDashboardOrigin: 'https://admin.example.com',
    });
  });

  it('fails fast and names every missing variable', () => {
    const message = configErrorMessage({});

    expect(message).toContain('NODE_ENV');
    expect(message).toContain('PORT');
    expect(message).toContain('LOG_LEVEL');
    expect(message).toContain('DATABASE_URL');
    expect(message).toContain('FIREBASE_SERVICE_ACCOUNT_PATH');
    expect(message).toContain('TURN_SHARED_SECRET');
    expect(message).toContain('TURN_URLS');
    expect(message).toContain('ADMIN_DASHBOARD_ORIGIN');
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
    ['TURN_SHARED_SECRET', 'short-secret'],
    ['TURN_URLS', 'stun:203.0.113.5:3478'],
    ['TURN_URLS', 'turn:203.0.113.5:3478,https://example.com'],
    ['ADMIN_DASHBOARD_ORIGIN', 'https://admin.example.com/dashboard'],
    ['ADMIN_DASHBOARD_ORIGIN', 'ftp://admin.example.com'],
    ['ADMIN_DASHBOARD_ORIGIN', '*'],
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
