import type { Clock } from '../../src/integrations/clock/clock.ts';

/** A clock that always reads the same time. */
export class FixedClock implements Clock {
  private readonly time: Date;

  constructor(time: Date) {
    this.time = time;
  }

  now(): Date {
    return new Date(this.time);
  }
}
