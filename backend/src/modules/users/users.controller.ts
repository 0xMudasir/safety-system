import type { Request, Response } from 'express';
import { getSignedInUser } from '../../core/auth/signed-in-user.ts';
import { HttpStatus } from '../../core/http/http-status.ts';
import type { ValidatedHandler } from '../../core/http/validate-request.ts';
import type {
  PutConsentRequest,
  PutPreferencesRequest,
  PutProfileRequest,
} from './users.schemas.ts';
import type { UsersService } from './users.service.ts';

/** Every endpoint acts on the signed-in user only: the account comes from the token (BR-11). */
export class UsersController {
  private readonly usersService: UsersService;

  constructor(usersService: UsersService) {
    this.usersService = usersService;
  }

  /** API-02 GET /me → 200 { profile, preferences, consent } */
  getMe = async (request: Request, response: Response): Promise<void> => {
    const me = await this.usersService.getMe(getSignedInUser(request).id);
    response.status(HttpStatus.OK).json(me);
  };

  /** API-03 PUT /me → 200 profile */
  putProfile: ValidatedHandler<PutProfileRequest> = async ({ body }, request, response) => {
    const profile = await this.usersService.saveProfile(getSignedInUser(request), body);
    response.status(HttpStatus.OK).json(profile);
  };

  /** API-04 PUT /me/preferences → 200 preferences */
  putPreferences: ValidatedHandler<PutPreferencesRequest> = async ({ body }, request, response) => {
    const preferences = await this.usersService.savePreferences(getSignedInUser(request).id, body);
    response.status(HttpStatus.OK).json(preferences);
  };

  /** API-05 PUT /me/consent → 200 consent */
  putConsent: ValidatedHandler<PutConsentRequest> = async ({ body }, request, response) => {
    const consent = await this.usersService.saveConsent(getSignedInUser(request).id, body);
    response.status(HttpStatus.OK).json(consent);
  };
}
