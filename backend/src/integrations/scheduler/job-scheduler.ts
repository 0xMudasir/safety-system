/** Runs background jobs on a schedule inside the backend service (DECISIONS A2.6). */
export interface JobScheduler {
  /**
   * Runs `task` whenever the cron expression matches, in UTC. A run that is still going
   * when the next one is due makes the next one skip.
   */
  schedule(name: string, cronExpression: string, task: () => Promise<void>): void;
  /** Stops every scheduled task; a run in progress finishes. */
  stopAll(): Promise<void>;
}
