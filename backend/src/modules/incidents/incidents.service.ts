import type { IncidentsRepository } from './incidents.repository.ts';

/** Emergency incidents (SRS 4.4 Incident). Other modules ask here who owns an incident. */
export class IncidentsService {
  private readonly repository: IncidentsRepository;

  constructor(repository: IncidentsRepository) {
    this.repository = repository;
  }

  /** The owner of a synced incident, or undefined if the server doesn't have it. */
  findOwnerId(incidentId: string): Promise<string | undefined> {
    return this.repository.findOwnerId(incidentId);
  }
}
