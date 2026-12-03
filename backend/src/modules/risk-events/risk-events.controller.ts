import { getSignedInUser } from '../../core/auth/signed-in-user.ts';
import { HttpStatus } from '../../core/http/http-status.ts';
import type { ValidatedHandler } from '../../core/http/validate-request.ts';
import type { PutRiskEventRequest } from './risk-events.schemas.ts';
import type { RiskEventsService } from './risk-events.service.ts';

export class RiskEventsController {
  private readonly riskEventsService: RiskEventsService;

  constructor(riskEventsService: RiskEventsService) {
    this.riskEventsService = riskEventsService;
  }

  /** API-11 PUT /risk-events/{id} → 200 risk event */
  putRiskEvent: ValidatedHandler<PutRiskEventRequest> = async (
    { params, body },
    request,
    response,
  ) => {
    const riskEvent = await this.riskEventsService.saveRiskEvent(
      getSignedInUser(request).id,
      params.id,
      body,
    );
    response.status(HttpStatus.OK).json(riskEvent);
  };
}
