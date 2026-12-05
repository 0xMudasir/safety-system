import { loadConfig } from './config/config.ts';
import { SHUTDOWN_SIGNALS } from './config/constants.ts';
import { createContainer } from './container.ts';
import { createLogger, LogLevel } from './core/logging/logger.ts';
import type { AppSocketServer } from './core/realtime/app-socket.ts';
import type { Database } from './db/database.ts';
import type { ScheduledJobs } from './jobs/scheduled-jobs.ts';

/**
 * Stops the scheduled jobs, disconnects the signaling sockets and stops accepting requests,
 * waits for open ones to finish, then closes the database. Closing Socket.IO also closes
 * its HTTP server.
 */
async function stop(
  jobs: ScheduledJobs,
  signaling: AppSocketServer,
  database: Database,
): Promise<void> {
  await jobs.stop();
  await new Promise<void>((resolve, reject) => {
    void signaling.close((error) => {
      if (error) {
        reject(error);
        return;
      }
      resolve();
    });
  });
  await database.close();
}

/**
 * Entry point: validates the configuration, starts the HTTP server and the scheduled jobs,
 * and stops them cleanly.
 */
function start(): void {
  const config = loadConfig(process.env);
  const { app, signaling, logger, database, jobs } = createContainer(config);

  const server = app.listen(config.port, (error) => {
    if (error) {
      logger.error('Server failed to start', { err: error });
      process.exitCode = 1;
      return;
    }
    logger.info('Server started', {
      port: config.port,
      nodeEnvironment: config.nodeEnvironment,
    });
    jobs.start();
  });
  signaling.attach(server);

  for (const signal of SHUTDOWN_SIGNALS) {
    process.once(signal, () => {
      logger.info('Server stopping', { signal });
      stop(jobs, signaling, database).catch((error: unknown) => {
        logger.error('Server did not stop cleanly', { err: error });
        process.exitCode = 1;
      });
    });
  }
}

try {
  start();
} catch (error) {
  createLogger(LogLevel.ERROR).error('Server failed to start', { err: error });
  process.exitCode = 1;
}
