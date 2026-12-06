import type { Messaging } from 'firebase-admin/messaging';
import { PUSH_EVENT_DATA_KEY } from '../../config/constants.ts';
import type { PushMessage, PushSender } from '../push/push-sender.ts';

/** The part of Firebase Messaging the sender needs; the real Messaging object fits it. */
export type PushMessaging = Pick<Messaging, 'send'>;

/**
 * Delivery settings of every push. Pushes are data messages, so the app shows the
 * notification itself, in the user's language (DECISIONS A3.10, D-016):
 * - Android: high priority, so the app is woken at once.
 * - iOS: a background push, which iOS delivers when the system allows (revisited at D4).
 */
const DELIVERY = {
  android: { priority: 'high' },
  apns: {
    headers: { 'apns-push-type': 'background', 'apns-priority': '5' },
    payload: { aps: { contentAvailable: true } },
  },
} as const;

/**
 * Sends pushes through Firebase Cloud Messaging (SRS 5.2, ADR-6), addressed to the phone's
 * Firebase installation ID, which the app registers as its `fcmToken` (API-03, D-030).
 */
export class FcmPushSender implements PushSender {
  private readonly messaging: PushMessaging;

  constructor(messaging: PushMessaging) {
    this.messaging = messaging;
  }

  async send(message: PushMessage): Promise<void> {
    await this.messaging.send({
      fid: message.deviceToken,
      data: { [PUSH_EVENT_DATA_KEY]: message.event, ...message.data },
      ...DELIVERY,
    });
  }
}
