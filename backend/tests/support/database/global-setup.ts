import { existsSync } from 'node:fs';
import { Client, escapeIdentifier } from 'pg';
import type { TestProject } from 'vitest/node';
import { runMigrations } from '../../../src/db/migrations.ts';
import { RecordingLogger } from '../recording-logger.ts';

declare module 'vitest' {
  export interface ProvidedContext {
    testDatabaseUrl: string;
  }
}

const LOCAL_ENVIRONMENT_FILE = '.env';
const TEST_DATABASE_SUFFIX = '_test';
const MAINTENANCE_DATABASE = 'postgres';

/**
 * TEST_DATABASE_URL comes from backend/.env on a development PC and from the workflow
 * in CI. The database name must end in _test, because this setup deletes it.
 */
function readTestDatabaseUrl(): URL {
  if (existsSync(LOCAL_ENVIRONMENT_FILE)) {
    process.loadEnvFile(LOCAL_ENVIRONMENT_FILE);
  }
  const value = process.env.TEST_DATABASE_URL;
  if (value === undefined || value === '') {
    throw new Error('Set TEST_DATABASE_URL (see backend/.env.example) to run the database tests');
  }
  const url = new URL(value);
  if (!databaseName(url).endsWith(TEST_DATABASE_SUFFIX)) {
    throw new Error(`The TEST_DATABASE_URL database name must end in ${TEST_DATABASE_SUFFIX}`);
  }
  return url;
}

function databaseName(url: URL): string {
  return decodeURIComponent(url.pathname.slice(1));
}

/** Drops and recreates the test database, so every run starts from an empty schema. */
async function recreateDatabase(url: URL): Promise<void> {
  const maintenanceUrl = new URL(url);
  maintenanceUrl.pathname = `/${MAINTENANCE_DATABASE}`;
  const client = new Client({ connectionString: maintenanceUrl.toString() });
  await client.connect();
  try {
    // Database names can't be query parameters; escapeIdentifier quotes the name safely.
    const name = escapeIdentifier(databaseName(url));
    await client.query(`DROP DATABASE IF EXISTS ${name} WITH (FORCE)`);
    await client.query(`CREATE DATABASE ${name}`);
  } finally {
    await client.end();
  }
}

export default async function setup(project: TestProject): Promise<void> {
  const url = readTestDatabaseUrl();
  await recreateDatabase(url);
  const databaseUrl = url.toString();
  await runMigrations({ databaseUrl, direction: 'up', logger: new RecordingLogger() });
  project.provide('testDatabaseUrl', databaseUrl);
}
