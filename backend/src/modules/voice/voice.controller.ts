import type { Request, Response } from 'express';
import { getSignedInUser } from '../../core/auth/signed-in-user.ts';
import { HttpStatus } from '../../core/http/http-status.ts';
import type { ValidatedHandler } from '../../core/http/validate-request.ts';
import type { PutVoiceSessionRequest } from './voice.schemas.ts';
import type { VoiceService } from './voice.service.ts';

export class VoiceController {
  private readonly voiceService: VoiceService;

  constructor(voiceService: VoiceService) {
    this.voiceService = voiceService;
  }

  /** API-22 GET /voice/turn-credentials → 200 {urls, username, credential, expiresAt} */
  getTurnCredentials = (request: Request, response: Response): void => {
    const credentials = this.voiceService.issueTurnCredentials(getSignedInUser(request).id);
    response.status(HttpStatus.OK).json(credentials);
  };

  /** API-23 PUT /voice-sessions/{id} → 200 session */
  putVoiceSession: ValidatedHandler<PutVoiceSessionRequest> = async (
    { params, body },
    request,
    response,
  ) => {
    const session = await this.voiceService.saveSession(
      getSignedInUser(request).id,
      params.id,
      body,
    );
    response.status(HttpStatus.OK).json(session);
  };
}
