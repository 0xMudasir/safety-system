import { readFileSync } from 'node:fs';
import { cert, initializeApp, type App, type ServiceAccount } from 'firebase-admin/app';
import { z } from 'zod';

const INVALID_KEY_FILE = 'The Firebase service account file is not a valid service account key';

/** The fields of a service account key file that the Admin SDK needs. */
const serviceAccountFileSchema = z.object({
  project_id: z.string().min(1),
  client_email: z.string().min(1),
  private_key: z.string().min(1),
});

/**
 * Reads the service account key. The errors never quote the file, because it holds the
 * private key (SEC-8): a JSON parse error message would include part of the text.
 */
function readServiceAccount(path: string): ServiceAccount {
  const text = readFileSync(path, 'utf8');
  let content: unknown;
  try {
    content = JSON.parse(text);
  } catch {
    throw new Error(INVALID_KEY_FILE);
  }
  const result = serviceAccountFileSchema.safeParse(content);
  if (!result.success) {
    throw new Error(INVALID_KEY_FILE);
  }
  return {
    projectId: result.data.project_id,
    clientEmail: result.data.client_email,
    privateKey: result.data.private_key,
  };
}

/**
 * Connects the Firebase Admin SDK to the team's Firebase project (SI-1, SI-2). Throws at
 * start-up when the key file is missing or invalid, so the server never runs without it.
 */
export function createFirebaseApp(serviceAccountPath: string): App {
  return initializeApp({ credential: cert(readServiceAccount(serviceAccountPath)) });
}
