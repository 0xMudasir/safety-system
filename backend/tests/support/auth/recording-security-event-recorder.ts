import type {
  SecurityEvent,
  SecurityEventRecorder,
} from '../../../src/core/auth/security-event.ts';

/** A SecurityEventRecorder fake that keeps every event in memory. */
export class RecordingSecurityEventRecorder implements SecurityEventRecorder {
  readonly events: SecurityEvent[] = [];

  record(event: SecurityEvent): Promise<void> {
    this.events.push(event);
    return Promise.resolve();
  }
}
