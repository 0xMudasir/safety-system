import type { Request, Response } from 'express';
import { getSignedInUser } from '../../core/auth/signed-in-user.ts';
import { HttpStatus } from '../../core/http/http-status.ts';
import type { ValidatedHandler } from '../../core/http/validate-request.ts';
import type {
  ListIncidentAlertsRequest,
  PostPushAlertsRequest,
  PutSmsAlertRequest,
} from './emergency-alerts.schemas.ts';
import type { EmergencyAlertsService } from './emergency-alerts.service.ts';

export class EmergencyAlertsController {
  private readonly alertsService: EmergencyAlertsService;

  constructor(alertsService: EmergencyAlertsService) {
    this.alertsService = alertsService;
  }

  /** API-18 POST /incidents/{id}/alerts → 200 status per contact */
  postPushAlerts: ValidatedHandler<PostPushAlertsRequest> = async (
    { params, body },
    request,
    response,
  ) => {
    const statuses = await this.alertsService.sendPushAlerts(
      getSignedInUser(request).id,
      params.id,
      body,
    );
    response.status(HttpStatus.OK).json(statuses);
  };

  /** API-19 PUT /emergency-alerts/{id} → 200 alert */
  putSmsAlert: ValidatedHandler<PutSmsAlertRequest> = async (
    { params, body },
    request,
    response,
  ) => {
    const saved = await this.alertsService.saveSmsAlert(
      getSignedInUser(request).id,
      params.id,
      body,
    );
    response.status(HttpStatus.OK).json(saved);
  };

  /** API-20 GET /incidents/{id}/alerts → 200 list */
  listIncidentAlerts: ValidatedHandler<ListIncidentAlertsRequest> = async (
    { params },
    request,
    response,
  ) => {
    const alerts = await this.alertsService.listIncidentAlerts(
      getSignedInUser(request).id,
      params.id,
    );
    response.status(HttpStatus.OK).json(alerts);
  };

  /** API-21 GET /emergencies → 200 list */
  listEmergencies = async (request: Request, response: Response): Promise<void> => {
    const emergencies = await this.alertsService.listEmergencies(getSignedInUser(request).id);
    response.status(HttpStatus.OK).json(emergencies);
  };
}
