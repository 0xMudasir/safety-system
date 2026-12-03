import type { Request, Response } from 'express';
import { getSignedInUser } from '../../core/auth/signed-in-user.ts';
import { HttpStatus } from '../../core/http/http-status.ts';
import type { ValidatedHandler } from '../../core/http/validate-request.ts';
import type {
  IncidentShareRequest,
  PutEvidenceRequest,
  PutIncidentRequest,
} from './incidents.schemas.ts';
import type { IncidentsService } from './incidents.service.ts';

export class IncidentsController {
  private readonly incidentsService: IncidentsService;

  constructor(incidentsService: IncidentsService) {
    this.incidentsService = incidentsService;
  }

  /** API-12 PUT /incidents/{id} → 200 incident */
  putIncident: ValidatedHandler<PutIncidentRequest> = async (
    { params, body },
    request,
    response,
  ) => {
    const incident = await this.incidentsService.saveIncident(
      getSignedInUser(request).id,
      params.id,
      body,
    );
    response.status(HttpStatus.OK).json(incident);
  };

  /** API-13 PUT /incidents/{id}/evidence/{evidenceId} → 200 evidence */
  putEvidence: ValidatedHandler<PutEvidenceRequest> = async (
    { params, body },
    request,
    response,
  ) => {
    const evidence = await this.incidentsService.saveEvidence(
      getSignedInUser(request).id,
      params.id,
      params.evidenceId,
      body,
    );
    response.status(HttpStatus.OK).json(evidence);
  };

  /** API-14 GET /incidents → 200 list */
  listIncidents = async (request: Request, response: Response): Promise<void> => {
    const incidents = await this.incidentsService.listOwnIncidents(getSignedInUser(request).id);
    response.status(HttpStatus.OK).json(incidents);
  };

  /** API-15 PUT /incidents/{id}/shares/{contactId} → 200 share */
  putShare: ValidatedHandler<IncidentShareRequest> = async ({ params }, request, response) => {
    const share = await this.incidentsService.shareIncident(
      getSignedInUser(request).id,
      params.id,
      params.contactId,
    );
    response.status(HttpStatus.OK).json(share);
  };

  /** API-16 DELETE /incidents/{id}/shares/{contactId} → 204 */
  deleteShare: ValidatedHandler<IncidentShareRequest> = async ({ params }, request, response) => {
    await this.incidentsService.stopSharing(
      getSignedInUser(request).id,
      params.id,
      params.contactId,
    );
    response.status(HttpStatus.NO_CONTENT).end();
  };

  /** API-17 GET /shared-incidents → 200 list */
  listSharedIncidents = async (request: Request, response: Response): Promise<void> => {
    const incidents = await this.incidentsService.listSharedIncidents(getSignedInUser(request).id);
    response.status(HttpStatus.OK).json(incidents);
  };
}
