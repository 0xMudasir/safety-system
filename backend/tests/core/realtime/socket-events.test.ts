import { describe, expect, it } from 'vitest';
import { AppError } from '../../../src/core/errors/app-error.ts';
import { ErrorCode } from '../../../src/core/errors/error-code.ts';
import { LogLevel } from '../../../src/core/logging/logger.ts';
import { reportSocketError } from '../../../src/core/realtime/socket-events.ts';
import { RecordingSecurityEventRecorder } from '../../support/auth/recording-security-event-recorder.ts';
import { RecordingLogger } from '../../support/recording-logger.ts';

function dependencies(): {
  securityEventRecorder: RecordingSecurityEventRecorder;
  logger: RecordingLogger;
} {
  return {
    securityEventRecorder: new RecordingSecurityEventRecorder(),
    logger: new RecordingLogger(),
  };
}

describe('reportSocketError (SRS 5.3 errors, SEC-8)', () => {
  it('SEC-8 records a refused socket event (403) once, as "SOCKET <event>"', async () => {
    const recording = dependencies();

    const body = await reportSocketError(
      new AppError(ErrorCode.FORBIDDEN, 'Not yours.'),
      'user-1',
      'join',
      recording,
    );

    expect(body).toEqual({ code: 'FORBIDDEN', message: 'Not yours.' });
    expect(recording.securityEventRecorder.events).toEqual([
      { type: 'unauthorized_request', userId: 'user-1', endpoint: 'SOCKET join' },
    ]);
  });

  it('SRS 5.3 answers a validation error with its code and records nothing', async () => {
    const recording = dependencies();

    const body = await reportSocketError(
      new AppError(ErrorCode.VALIDATION_FAILED, 'Bad fields.'),
      'user-1',
      'offer',
      recording,
    );

    expect(body).toEqual({ code: 'VALIDATION_FAILED', message: 'Bad fields.' });
    expect(recording.securityEventRecorder.events).toEqual([]);
  });

  it('SED-8 hides an unexpected error behind INTERNAL_ERROR and logs it', async () => {
    const recording = dependencies();

    const body = await reportSocketError(new Error('database down'), 'user-1', 'join', recording);

    expect(body).toEqual({ code: 'INTERNAL_ERROR', message: 'An unexpected error occurred.' });
    expect(recording.logger.entriesAt(LogLevel.ERROR)).toEqual([
      {
        level: LogLevel.ERROR,
        message: 'Socket event failed',
        context: expect.objectContaining({ event: 'join' }) as object,
      },
    ]);
  });
});
