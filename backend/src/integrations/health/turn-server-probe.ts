import { connect } from 'node:net';
import { HEALTH_CHECK_TIMEOUT_MILLISECONDS, TURN_DEFAULT_PORT } from '../../config/constants.ts';
import { HealthComponent, type HealthProbe } from './health-probe.ts';

export interface TurnServerAddress {
  readonly host: string;
  readonly port: number;
}

/** The host and port of a TURN or TURNS address, such as turn:203.0.113.5:3478?transport=udp. */
export function turnServerAddressOf(url: string): TurnServerAddress {
  const match = /^(turns?):(\[[^\]]+\]|[^:?]+)(?::(\d+))?(?:\?.*)?$/.exec(url);
  const [, scheme, host, port] = match ?? [];
  if (scheme === undefined || host === undefined) {
    throw new Error('Not a TURN address');
  }
  const defaultPort = scheme === 'turns' ? TURN_DEFAULT_PORT.turns : TURN_DEFAULT_PORT.turn;
  return {
    host: host.replace(/^\[|\]$/g, ''),
    port: port === undefined ? defaultPort : Number(port),
  };
}

/**
 * The TURN server is up when it accepts a connection on its port. coturn listens on TCP
 * as well as UDP, so this works for TURN and TURNS addresses alike.
 */
export class TurnServerProbe implements HealthProbe {
  readonly component = HealthComponent.TURN;
  private readonly address: TurnServerAddress;

  constructor(address: TurnServerAddress) {
    this.address = address;
  }

  check(): Promise<void> {
    return new Promise((resolve, reject) => {
      const socket = connect(this.address.port, this.address.host);
      socket.once('connect', () => {
        socket.end();
        resolve();
      });
      socket.once('error', (error) => {
        socket.destroy();
        reject(error);
      });
      socket.setTimeout(HEALTH_CHECK_TIMEOUT_MILLISECONDS, () => {
        socket.destroy();
        reject(new Error('The TURN server did not answer in time'));
      });
    });
  }
}
