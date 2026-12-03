import { Router } from 'express';
import { ApiRoute } from '../../config/constants.ts';
import { validateRequest } from '../../core/http/validate-request.ts';
import type { IncidentsController } from './incidents.controller.ts';
import {
  incidentShareRequest,
  putEvidenceRequest,
  putIncidentRequest,
} from './incidents.schemas.ts';

/** API-12 to API-17. Mounted with the user routers, so each needs a user token (SRS 5.3). */
export function createIncidentsRouter(controller: IncidentsController): Router {
  const router = Router();
  router.get(ApiRoute.INCIDENTS, controller.listIncidents);
  router.put(ApiRoute.INCIDENT, validateRequest(putIncidentRequest, controller.putIncident));
  router.put(
    ApiRoute.INCIDENT_EVIDENCE,
    validateRequest(putEvidenceRequest, controller.putEvidence),
  );
  router.put(ApiRoute.INCIDENT_SHARE, validateRequest(incidentShareRequest, controller.putShare));
  router.delete(
    ApiRoute.INCIDENT_SHARE,
    validateRequest(incidentShareRequest, controller.deleteShare),
  );
  router.get(ApiRoute.SHARED_INCIDENTS, controller.listSharedIncidents);
  return router;
}
