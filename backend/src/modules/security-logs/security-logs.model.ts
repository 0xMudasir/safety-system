import type { SecurityEventType } from '../../core/auth/security-event.ts';

/** One security log entry as admins see it (API-32, SEC-8): never a body or a token. */
export interface SecurityLogEntry {
  readonly id: string;
  readonly eventType: SecurityEventType;
  /** Null when the token was missing or refused. */
  readonly userId: string | null;
  readonly endpoint: string;
  readonly occurredAt: Date;
}
