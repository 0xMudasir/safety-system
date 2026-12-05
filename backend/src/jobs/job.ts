/** A task the backend runs on its own schedule (DECISIONS A2.6). */
export interface Job {
  /** Names the job in the logs. */
  readonly name: string;
  /** A cron expression in UTC, from JobSchedule. */
  readonly schedule: string;
  run(): Promise<void>;
}
