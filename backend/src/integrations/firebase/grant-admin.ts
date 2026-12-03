import { deleteApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { z } from 'zod';
import { loadConfig } from '../../config/config.ts';
import { createLogger, LogLevel } from '../../core/logging/logger.ts';
import { createFirebaseApp } from './firebase-app.ts';
import { FirebaseAdminRole } from './firebase-admin-role.ts';

/**
 * Command line: npm run admin:grant -- <email>
 *
 * Gives the Firebase account with this email address the admin role (CON-5). The account
 * must exist already. The person then signs out of the dashboard and in again.
 */
async function grantAdmin(emailArgument: string | undefined): Promise<void> {
  const email = z.email().safeParse(emailArgument);
  if (!email.success) {
    throw new Error('Pass the email address: npm run admin:grant -- <email>');
  }
  const config = loadConfig(process.env);
  const logger = createLogger(config.logLevel);
  const firebaseApp = createFirebaseApp(config.firebaseServiceAccountPath);
  try {
    const userId = await new FirebaseAdminRole(getAuth(firebaseApp)).grant(email.data);
    logger.info('Admin role granted; it applies after the next sign-in', { userId });
  } finally {
    await deleteApp(firebaseApp);
  }
}

try {
  await grantAdmin(process.argv[2]);
} catch (error) {
  createLogger(LogLevel.ERROR).error('Admin role not granted', { err: error });
  process.exitCode = 1;
}
