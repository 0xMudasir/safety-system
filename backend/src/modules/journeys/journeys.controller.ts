import { getSignedInUser } from '../../core/auth/signed-in-user.ts';
import { HttpStatus } from '../../core/http/http-status.ts';
import type { ValidatedHandler } from '../../core/http/validate-request.ts';
import type { PutJourneyRequest } from './journeys.schemas.ts';
import type { JourneysService } from './journeys.service.ts';

export class JourneysController {
  private readonly journeysService: JourneysService;

  constructor(journeysService: JourneysService) {
    this.journeysService = journeysService;
  }

  /** API-10 PUT /journeys/{id} → 200 journey */
  putJourney: ValidatedHandler<PutJourneyRequest> = async ({ params, body }, request, response) => {
    const journey = await this.journeysService.saveJourney(
      getSignedInUser(request).id,
      params.id,
      body,
    );
    response.status(HttpStatus.OK).json(journey);
  };
}
