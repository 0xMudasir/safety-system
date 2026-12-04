/** The current time. Behind an interface so tests can fix it (CLAUDE.md §5). */
export interface Clock {
  now(): Date;
}

export const systemClock: Clock = {
  now: () => new Date(),
};
