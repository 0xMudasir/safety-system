import { loadConfig } from './config/config.ts';
import { SHUTDOWN_SIGNALS } from './config/constants.ts';
import { createContainer } from './container.ts';
import { createLogger, LogLevel } from './core/logging/logger.ts';

/** Entry point: validates the configuration, starts the HTTP server and stops it cleanly. */
function start(): void {
  const config = loadConfig(process.env);
  const { app, logger } = createContainer(config);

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
  });

  for (const signal of SHUTDOWN_SIGNALS) {
    process.once(signal, () => {
      logger.info('Server stopping', { signal });
      server.close((error) => {
        if (error) {
          logger.error('Server did not stop cleanly', { err: error });
          process.exitCode = 1;
        }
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
