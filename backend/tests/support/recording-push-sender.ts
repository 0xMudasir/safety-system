import type { PushMessage, PushSender } from '../../src/integrations/push/push-sender.ts';

/** A PushSender fake that keeps every push in memory; it can refuse chosen phones. */
export class RecordingPushSender implements PushSender {
  readonly messages: PushMessage[] = [];
  private readonly refusedTokens = new Set<string>();

  /** Pushes to this phone are refused, as FCM refuses an expired token. */
  refuse(deviceToken: string): void {
    this.refusedTokens.add(deviceToken);
  }

  /** Pushes to this phone go through again, as when the push service recovers. */
  allow(deviceToken: string): void {
    this.refusedTokens.delete(deviceToken);
  }

  send(message: PushMessage): Promise<void> {
    if (this.refusedTokens.has(message.deviceToken)) {
      return Promise.reject(new Error('The push service refused the message'));
    }
    this.messages.push(message);
    return Promise.resolve();
  }
}
