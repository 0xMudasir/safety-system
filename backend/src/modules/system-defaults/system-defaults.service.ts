import type { SafetyPreferences } from './system-defaults.model.ts';
import type { SystemDefaultsRepository } from './system-defaults.repository.ts';

/** System-wide default settings, set by an administrator (BR-2, API-34, API-35). */
export class SystemDefaultsService {
  private readonly repository: SystemDefaultsRepository;

  constructor(repository: SystemDefaultsRepository) {
    this.repository = repository;
  }

  /** The values a user gets for every safety preference they haven't changed (BR-2). */
  getSafetyPreferenceDefaults(): Promise<SafetyPreferences> {
    return this.repository.findSafetyPreferenceDefaults();
  }
}
