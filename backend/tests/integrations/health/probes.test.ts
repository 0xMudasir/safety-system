import { createServer as createHttpServer, type Server as HttpServer } from 'node:http';
import { createServer as createTcpServer, type AddressInfo, type Server } from 'node:net';
import { Server as SocketIoServer } from 'socket.io';
import { afterEach, describe, expect, it } from 'vitest';
import { SIGNALING_HANDSHAKE_QUERY, SIGNALING_PATH } from '../../../src/config/constants.ts';
import type { QueryRunner } from '../../../src/db/query-runner.ts';
import { DatabaseProbe } from '../../../src/integrations/health/database-probe.ts';
import { SignalingProbe } from '../../../src/integrations/health/signaling-probe.ts';
import {
  TurnServerProbe,
  turnServerAddressOf,
} from '../../../src/integrations/health/turn-server-probe.ts';

const LOCALHOST = '127.0.0.1';
const toClose: { close(): unknown }[] = [];

afterEach(async () => {
  await Promise.all(
    toClose.splice(0).map(
      (server) =>
        new Promise<void>((resolve) => {
          server.close();
          resolve();
        }),
    ),
  );
});

async function listening(server: Server | HttpServer): Promise<number> {
  toClose.push(server);
  await new Promise<void>((resolve) => server.listen(0, LOCALHOST, resolve));
  return (server.address() as AddressInfo).port;
}

/** A port nothing listens on: one that was free a moment ago. */
async function closedPort(): Promise<number> {
  const server = createTcpServer();
  const port = await listening(server);
  await new Promise<void>((resolve) => {
    server.close(() => {
      resolve();
    });
  });
  return port;
}

describe('turnServerAddressOf (API-30)', () => {
  it.each([
    ['turn:203.0.113.5:3478?transport=udp', { host: '203.0.113.5', port: 3478 }],
    ['turn:turn.example.com', { host: 'turn.example.com', port: 3478 }],
    ['turns:turn.example.com:443?transport=tcp', { host: 'turn.example.com', port: 443 }],
    ['turns:turn.example.com', { host: 'turn.example.com', port: 5349 }],
    ['turn:[2001:db8::1]:3478', { host: '2001:db8::1', port: 3478 }],
  ])('reads the host and port of %s', (url, address) => {
    expect(turnServerAddressOf(url)).toEqual(address);
  });

  it('refuses an address that is not TURN', () => {
    expect(() => turnServerAddressOf('stun:203.0.113.5:3478')).toThrow('Not a TURN address');
  });
});

describe('TurnServerProbe (API-30, AVL-1)', () => {
  it('AVL-1 finds the TURN server up when it accepts a connection', async () => {
    const port = await listening(createTcpServer((socket) => socket.end()));

    await expect(new TurnServerProbe({ host: LOCALHOST, port }).check()).resolves.toBeUndefined();
  });

  it('AVL-1 finds the TURN server down when nothing listens', async () => {
    const port = await closedPort();

    await expect(new TurnServerProbe({ host: LOCALHOST, port }).check()).rejects.toThrow();
  });
});

describe('SignalingProbe (API-30, AVL-1)', () => {
  it('AVL-1 finds the signaling up when Socket.IO answers the handshake', async () => {
    const httpServer = createHttpServer();
    const signaling = new SocketIoServer(httpServer, { path: SIGNALING_PATH });
    toClose.push(signaling);
    const port = await listening(httpServer);

    const probe = new SignalingProbe(
      `http://${LOCALHOST}:${String(port)}${SIGNALING_PATH}/${SIGNALING_HANDSHAKE_QUERY}`,
    );

    await expect(probe.check()).resolves.toBeUndefined();
  });

  it('AVL-1 finds the signaling down when the endpoint answers with an error', async () => {
    const port = await listening(
      createHttpServer((_request, response) => {
        response.statusCode = 404;
        response.end();
      }),
    );

    const probe = new SignalingProbe(
      `http://${LOCALHOST}:${String(port)}${SIGNALING_PATH}/${SIGNALING_HANDSHAKE_QUERY}`,
    );

    await expect(probe.check()).rejects.toThrow('The signaling handshake answered 404');
  });

  it('AVL-1 finds the signaling down when nothing listens', async () => {
    const port = await closedPort();

    await expect(
      new SignalingProbe(`http://${LOCALHOST}:${String(port)}${SIGNALING_PATH}/`).check(),
    ).rejects.toThrow();
  });
});

describe('DatabaseProbe (API-30, AVL-1)', () => {
  it('AVL-1 finds the database down when a query fails', async () => {
    const unreachable: QueryRunner = {
      many: () => Promise.reject(new Error('connect ECONNREFUSED')),
      one: () => Promise.reject(new Error('connect ECONNREFUSED')),
      execute: () => Promise.reject(new Error('connect ECONNREFUSED')),
    };

    await expect(new DatabaseProbe(unreachable).check()).rejects.toThrow('ECONNREFUSED');
  });
});
