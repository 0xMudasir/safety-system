import { LogLevel, type LogContext, type Logger } from '../../src/core/logging/logger.ts';

export interface LogEntry {
  readonly level: LogLevel;
  readonly message: string;
  readonly context: LogContext;
}

/** A Logger fake that keeps every entry in memory, so tests can check what was logged. */
export class RecordingLogger implements Logger {
  readonly entries: LogEntry[] = [];

  info(message: string, context: LogContext = {}): void {
    this.entries.push({ level: LogLevel.INFO, message, context });
  }

  warn(message: string, context: LogContext = {}): void {
    this.entries.push({ level: LogLevel.WARN, message, context });
  }

  error(message: string, context: LogContext = {}): void {
    this.entries.push({ level: LogLevel.ERROR, message, context });
  }

  entriesAt(level: LogLevel): LogEntry[] {
    return this.entries.filter((entry) => entry.level === level);
  }
}
