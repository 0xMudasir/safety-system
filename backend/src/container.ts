import type { Express } from 'express';
import { getAuth } from 'firebase-admin/auth';
import { buildApp } from './app.ts';
import type { AppConfig } from './config/config.ts';
import { createAuthentication } from './core/auth/authentication.ts';
import { createLogger, type Logger } from './core/logging/logger.ts';
import { createDatabase, type Database } from './db/database.ts';
import { createFirebaseApp } from './integrations/firebase/firebase-app.ts';
import { FirebaseTokenVerifier } from './integrations/firebase/firebase-token-verifier.ts';
import { RandomInviteCodeGenerator } from './integrations/invite-codes/invite-code-generator.ts';
import { ContactsController } from './modules/contacts/contacts.controller.ts';
import { ContactsRepository } from './modules/contacts/contacts.repository.ts';
import { createContactsRouter } from './modules/contacts/contacts.routes.ts';
import { ContactsService } from './modules/contacts/contacts.service.ts';
import { HealthController } from './modules/health/health.controller.ts';
import { createHealthRouter } from './modules/health/health.routes.ts';
import { HealthService } from './modules/health/health.service.ts';
import { IncidentsRepository } from './modules/incidents/incidents.repository.ts';
import { IncidentsService } from './modules/incidents/incidents.service.ts';
import { JourneysController } from './modules/journeys/journeys.controller.ts';
import { JourneysRepository } from './modules/journeys/journeys.repository.ts';
import { createJourneysRouter } from './modules/journeys/journeys.routes.ts';
import { JourneysService } from './modules/journeys/journeys.service.ts';
import { RiskEventsController } from './modules/risk-events/risk-events.controller.ts';
import { RiskEventsRepository } from './modules/risk-events/risk-events.repository.ts';
import { createRiskEventsRouter } from './modules/risk-events/risk-events.routes.ts';
import { RiskEventsService } from './modules/risk-events/risk-events.service.ts';
import { SecurityLogsRepository } from './modules/security-logs/security-logs.repository.ts';
import { SecurityLogsService } from './modules/security-logs/security-logs.service.ts';
import { SystemDefaultsRepository } from './modules/system-defaults/system-defaults.repository.ts';
import { SystemDefaultsService } from './modules/system-defaults/system-defaults.service.ts';
import { UsersController } from './modules/users/users.controller.ts';
import { UsersRepository } from './modules/users/users.repository.ts';
import { createUsersRouter } from './modules/users/users.routes.ts';
import { UsersService } from './modules/users/users.service.ts';

export interface Container {
  readonly app: Express;
  readonly logger: Logger;
  readonly database: Database;
}

/**
 * The composition root: the only place that creates services and wires them together.
 * Modules receive what they need through their constructors.
 */
export function createContainer(config: AppConfig): Container {
  const logger = createLogger(config.logLevel);
  const database = createDatabase(config.databaseUrl, logger);
  const firebaseApp = createFirebaseApp(config.firebaseServiceAccountPath);

  const systemDefaultsService = new SystemDefaultsService(new SystemDefaultsRepository(database));
  const usersService = new UsersService(new UsersRepository(database), systemDefaultsService);
  const contactsService = new ContactsService(
    new ContactsRepository(database),
    usersService,
    new RandomInviteCodeGenerator(),
  );
  const journeysService = new JourneysService(new JourneysRepository(database), usersService);
  const incidentsService = new IncidentsService(new IncidentsRepository(database));
  const riskEventsService = new RiskEventsService(
    new RiskEventsRepository(database),
    usersService,
    journeysService,
    incidentsService,
  );
  const securityLogsService = new SecurityLogsService(new SecurityLogsRepository(database));
  const healthController = new HealthController(new HealthService());

  const authentication = createAuthentication({
    tokenVerifier: new FirebaseTokenVerifier(getAuth(firebaseApp)),
    accountStanding: usersService,
  });

  const app = buildApp({
    logger,
    authentication,
    securityEventRecorder: securityLogsService,
    publicRouters: [createHealthRouter(healthController)],
    userRouters: [
      createUsersRouter(new UsersController(usersService)),
      createContactsRouter(new ContactsController(contactsService)),
      createJourneysRouter(new JourneysController(journeysService)),
      createRiskEventsRouter(new RiskEventsController(riskEventsService)),
    ],
    adminRouters: [],
  });

  return { app, logger, database };
}
