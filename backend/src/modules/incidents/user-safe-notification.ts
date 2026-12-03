import type { Logger } from '../../core/logging/logger.ts';
import { PushEvent, type PushSender } from '../../integrations/push/push-sender.ts';
import type { ContactsService } from '../contacts/contacts.service.ts';
import type { Profile } from '../users/users.model.ts';
import type { UsersService } from '../users/users.service.ts';

export interface UserSafeNotificationDependencies {
  readonly contactsService: ContactsService;
  readonly usersService: UsersService;
  readonly pushSender: PushSender;
  readonly logger: Logger;
}

/**
 * Tells the user's active contacts selected for SOS sharing that the user is safe, with
 * one push to each contact's phone (FR-1, API-12, BR-7). A push that fails is logged and
 * does not fail the sync, because the end of the incident is already stored (BR-14).
 */
export class UserSafeNotification {
  private readonly contactsService: ContactsService;
  private readonly usersService: UsersService;
  private readonly pushSender: PushSender;
  private readonly logger: Logger;

  constructor(dependencies: UserSafeNotificationDependencies) {
    this.contactsService = dependencies.contactsService;
    this.usersService = dependencies.usersService;
    this.pushSender = dependencies.pushSender;
    this.logger = dependencies.logger;
  }

  async send(owner: Profile, incidentId: string): Promise<void> {
    const recipients = await this.contactsService.listSosRecipients(owner.id);
    const deviceTokens = await this.usersService.findPushTokens(
      recipients.map((recipient) => recipient.contactUserId),
    );
    const results = await Promise.allSettled(
      [...deviceTokens.values()].map((deviceToken) =>
        this.pushSender.send({
          deviceToken,
          event: PushEvent.USER_SAFE,
          data: { incidentId, ownerName: owner.name },
        }),
      ),
    );
    const failures = results.filter((result) => result.status === 'rejected');
    const [firstFailure] = failures;
    if (firstFailure !== undefined) {
      this.logger.warn('Some "user is safe" pushes were not sent', {
        incidentId,
        failed: failures.length,
        sent: results.length - failures.length,
        err: firstFailure.reason,
      });
    }
  }
}
