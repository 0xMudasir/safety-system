import { HEALTH_CHECK_TIMEOUT_MILLISECONDS } from '../../config/constants.ts';
import { HealthComponent, type HealthProbe } from './health-probe.ts';

/**
 * The voice signaling is up when its Socket.IO endpoint answers a handshake over HTTP, as
 * a phone's first request would. No sign-in is attempted, so nothing is logged as refused.
 */
export class SignalingProbe implements HealthProbe {
  readonly component = HealthComponent.SIGNALING;
  private readonly handshakeUrl: string;

  /** `handshakeUrl`: the signaling path with the handshake query, on this server. */
  constructor(handshakeUrl: string) {
    this.handshakeUrl = handshakeUrl;
  }

  async check(): Promise<void> {
    const response = await fetch(this.handshakeUrl, {
      signal: AbortSignal.timeout(HEALTH_CHECK_TIMEOUT_MILLISECONDS),
    });
    await response.body?.cancel();
    if (!response.ok) {
      throw new Error(`The signaling handshake answered ${String(response.status)}`);
    }
  }
}
