import type { DefaultEventsMap, Server, Socket } from 'socket.io';

/** What the server keeps on each connection, once its sign-in token is verified. */
export interface SocketData {
  userId: string;
}

export type AppSocket = Socket<DefaultEventsMap, DefaultEventsMap, DefaultEventsMap, SocketData>;
export type AppSocketServer = Server<
  DefaultEventsMap,
  DefaultEventsMap,
  DefaultEventsMap,
  SocketData
>;
