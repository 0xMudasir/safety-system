import { assertNewOrOwnedBy } from '../../core/auth/ownership.ts';
import type { UsersService } from '../users/users.service.ts';
import type { Journey, JourneySummary } from './journeys.model.ts';
import type { JourneysRepository } from './journeys.repository.ts';

/** Journey summary sync (FR-14, FR-21, BR-13). Monitoring itself runs on the phone. */
export class JourneysService {
  private readonly repository: JourneysRepository;
  private readonly usersService: UsersService;

  constructor(repository: JourneysRepository, usersService: UsersService) {
    this.repository = repository;
    this.usersService = usersService;
  }

  /**
   * API-10: stores the summary the phone sends. A resend overwrites the same journey, so a
   * retried sync never makes a duplicate (BR-13, REL-5). Another user's ID is refused (403).
   */
  async saveJourney(userId: string, journeyId: string, journey: JourneySummary): Promise<Journey> {
    await this.usersService.requireProfile(userId);
    assertNewOrOwnedBy(await this.repository.findOwnerId(journeyId), userId);
    return this.repository.save(userId, journeyId, journey);
  }

  /** The owner of a synced journey, or undefined if the server doesn't have it. */
  findOwnerId(journeyId: string): Promise<string | undefined> {
    return this.repository.findOwnerId(journeyId);
  }
}
