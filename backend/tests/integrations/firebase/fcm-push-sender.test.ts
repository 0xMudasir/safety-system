import type { Message } from 'firebase-admin/messaging';
import { describe, expect, it } from 'vitest';
import {
  FcmPushSender,
  type PushMessaging,
} from '../../../src/integrations/firebase/fcm-push-sender.ts';
import { PushEvent } from '../../../src/integrations/push/push-sender.ts';

/** Keeps what would go to FCM; can fail like FCM does. */
class FakeMessaging implements PushMessaging {
  readonly sent: Message[] = [];
  failure: Error | undefined;

  send(message: Message): Promise<string> {
    if (this.failure !== undefined) {
      return Promise.reject(this.failure);
    }
    this.sent.push(message);
    return Promise.resolve('projects/test/messages/1');
  }
}

const USER_SAFE_PUSH = {
  deviceToken: 'installation-id-of-the-contact',
  event: PushEvent.USER_SAFE,
  data: { incidentId: 'incident-1', ownerName: 'Ayesha Khan' },
};

describe('FcmPushSender', () => {
  it('FR-1 SI-2 sends a data push to the installation ID of the phone, naming the event, so the app shows its own text (A3.10)', async () => {
    const messaging = new FakeMessaging();

    await new FcmPushSender(messaging).send(USER_SAFE_PUSH);

    expect(messaging.sent).toEqual([
      {
        fid: 'installation-id-of-the-contact',
        data: { event: 'user_safe', incidentId: 'incident-1', ownerName: 'Ayesha Khan' },
        android: { priority: 'high' },
        apns: {
          headers: { 'apns-push-type': 'background', 'apns-priority': '5' },
          payload: { aps: { contentAvailable: true } },
        },
      },
    ]);
  });

  it('FR-1 sends no notification text, which would be in one language only (CLAUDE.md §4 item 16)', async () => {
    const messaging = new FakeMessaging();

    await new FcmPushSender(messaging).send(USER_SAFE_PUSH);

    expect(messaging.sent[0]).not.toHaveProperty('notification');
  });

  it('BR-14 passes on a refusal from FCM, so the caller can log it', async () => {
    const messaging = new FakeMessaging();
    messaging.failure = new Error('Requested entity was not found.');

    await expect(new FcmPushSender(messaging).send(USER_SAFE_PUSH)).rejects.toThrow(
      'Requested entity was not found.',
    );
  });
});
