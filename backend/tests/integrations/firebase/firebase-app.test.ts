import { generateKeyPairSync } from 'node:crypto';
import { mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { deleteApp } from 'firebase-admin/app';
import { afterAll, describe, expect, it } from 'vitest';
import { createFirebaseApp } from '../../../src/integrations/firebase/firebase-app.ts';

const PRIVATE_KEY_TEXT = 'PRIVATE-KEY-THAT-MUST-NOT-APPEAR';

const directory = mkdtempSync(join(tmpdir(), 'firebase-app-test-'));

function keyFile(name: string, content: string): string {
  const path = join(directory, name);
  writeFileSync(path, content);
  return path;
}

function errorMessage(create: () => unknown): string {
  try {
    create();
  } catch (error) {
    return error instanceof Error ? error.message : String(error);
  }
  throw new Error('createFirebaseApp accepted an invalid key file');
}

describe('createFirebaseApp (SI-1, SEC-8)', () => {
  afterAll(() => {
    rmSync(directory, { recursive: true, force: true });
  });

  it('SI-1 fails at start-up when the key file is missing', () => {
    expect(() => createFirebaseApp(join(directory, 'missing.json'))).toThrow(/ENOENT/);
  });

  it('SEC-8 refuses a key file that is not JSON without quoting its contents', () => {
    const path = keyFile('broken.json', `{"private_key": "${PRIVATE_KEY_TEXT}"`);

    const message = errorMessage(() => createFirebaseApp(path));

    expect(message).toBe('The Firebase service account file is not a valid service account key');
    expect(message).not.toContain(PRIVATE_KEY_TEXT);
  });

  it('SEC-8 refuses a JSON file without the service account fields', () => {
    const path = keyFile('incomplete.json', JSON.stringify({ private_key: PRIVATE_KEY_TEXT }));

    const message = errorMessage(() => createFirebaseApp(path));

    expect(message).not.toContain(PRIVATE_KEY_TEXT);
  });

  it('SI-1 connects with a valid service account key', async () => {
    const { privateKey } = generateKeyPairSync('rsa', {
      modulusLength: 2048,
      privateKeyEncoding: { type: 'pkcs8', format: 'pem' },
      publicKeyEncoding: { type: 'spki', format: 'pem' },
    });
    const path = keyFile(
      'valid.json',
      JSON.stringify({
        type: 'service_account',
        project_id: 'demo-safety-system',
        client_email: 'firebase-adminsdk@demo-safety-system.iam.gserviceaccount.com',
        private_key: privateKey,
      }),
    );

    const firebaseApp = createFirebaseApp(path);

    expect(firebaseApp.options.credential).toBeDefined();
    await deleteApp(firebaseApp);
  });
});
