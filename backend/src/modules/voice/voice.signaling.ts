import { VOICE_ROOM_PREFIX } from '../../config/constants.ts';
import type { AppSocket, AppSocketServer } from '../../core/realtime/app-socket.ts';
import {
  handleSocketEvent,
  type SocketEventDependencies,
} from '../../core/realtime/socket-events.ts';
import { AppError } from '../../core/errors/app-error.ts';
import { ErrorCode } from '../../core/errors/error-code.ts';
import { ErrorMessage } from '../../core/errors/error-message.ts';
import { SignalingEvent, type VoicePeer } from './voice.model.ts';
import {
  iceCandidatePayload,
  sessionDescriptionPayload,
  voiceSessionPayload,
} from './voice.schemas.ts';
import type { VoiceService } from './voice.service.ts';

export interface VoiceSignalingDependencies extends SocketEventDependencies {
  readonly voiceService: VoiceService;
}

/** Each incident's voice session is one Socket.IO room. */
function roomOf(incidentId: string): string {
  return `${VOICE_ROOM_PREFIX}${incidentId}`;
}

function incidentIdOf(room: string): string | undefined {
  return room.startsWith(VOICE_ROOM_PREFIX) ? room.slice(VOICE_ROOM_PREFIX.length) : undefined;
}

/**
 * The signaling of SOS voice sessions (SRS 5.3 Voice Signaling, FR-29, FR-31, FR-33).
 * The server only passes WebRTC set-up messages between the participants of one incident;
 * the voice itself goes between the phones, through the TURN relay when needed, and is
 * never recorded (PRV-2).
 */
export function registerVoiceSignaling(
  server: AppSocketServer,
  dependencies: VoiceSignalingDependencies,
): void {
  server.on('connection', (socket) => {
    const { userId } = socket.data;

    /** join: allowed participants enter the room; the others learn of the new peer. */
    handleSocketEvent(
      socket,
      SignalingEvent.JOIN,
      voiceSessionPayload,
      async ({ incidentId }) => {
        await dependencies.voiceService.authorizeJoin(userId, incidentId);
        const room = roomOf(incidentId);
        const peers: VoicePeer[] = (await server.in(room).fetchSockets())
          .filter((peer) => peer.id !== socket.id)
          .map((peer) => ({ peerId: peer.id, userId: peer.data.userId }));
        if (!socket.rooms.has(room)) {
          await socket.join(room);
          socket.to(room).emit(SignalingEvent.JOIN, { incidentId, peerId: socket.id, userId });
        }
        return { peers };
      },
      dependencies,
    );

    /**
     * offer, answer, ice-candidate: passed only to a participant of the same session. The
     * sender must still be allowed to join: a contact whose SOS voice was turned off, or
     * anyone once the emergency has ended, is taken out of the session and refused.
     */
    const relay = async (
      event: SignalingEvent,
      incidentId: string,
      to: string,
      signal: object,
    ): Promise<object> => {
      const room = roomOf(incidentId);
      if (!socket.rooms.has(room)) {
        throw new AppError(ErrorCode.FORBIDDEN, ErrorMessage.JOIN_VOICE_SESSION_FIRST);
      }
      try {
        await dependencies.voiceService.authorizeJoin(userId, incidentId);
      } catch (error) {
        if (error instanceof AppError) {
          await leave(socket, incidentId);
        }
        throw error;
      }
      if (server.sockets.adapter.rooms.get(room)?.has(to) !== true) {
        throw new AppError(ErrorCode.NOT_FOUND, ErrorMessage.PEER_NOT_IN_VOICE_SESSION);
      }
      server.to(to).emit(event, { incidentId, from: socket.id, userId, ...signal });
      return {};
    };
    for (const event of [SignalingEvent.OFFER, SignalingEvent.ANSWER]) {
      handleSocketEvent(
        socket,
        event,
        sessionDescriptionPayload,
        ({ incidentId, to, sdp }) => relay(event, incidentId, to, { sdp }),
        dependencies,
      );
    }
    handleSocketEvent(
      socket,
      SignalingEvent.ICE_CANDIDATE,
      iceCandidatePayload,
      ({ incidentId, to, candidate }) =>
        relay(SignalingEvent.ICE_CANDIDATE, incidentId, to, { candidate }),
      dependencies,
    );

    /** leave: the others are told, so they can close their connection to this peer. */
    handleSocketEvent(
      socket,
      SignalingEvent.LEAVE,
      voiceSessionPayload,
      async ({ incidentId }) => {
        await leave(socket, incidentId);
        return {};
      },
      dependencies,
    );

    /** A lost connection leaves every session it was in (FR-33: shown as disconnected). */
    socket.on('disconnecting', () => {
      for (const room of socket.rooms) {
        const incidentId = incidentIdOf(room);
        if (incidentId !== undefined) {
          socket.to(room).emit(SignalingEvent.LEAVE, { incidentId, peerId: socket.id, userId });
        }
      }
    });
  });
}

async function leave(socket: AppSocket, incidentId: string): Promise<void> {
  const room = roomOf(incidentId);
  if (!socket.rooms.has(room)) {
    return;
  }
  await socket.leave(room);
  socket.to(room).emit(SignalingEvent.LEAVE, {
    incidentId,
    peerId: socket.id,
    userId: socket.data.userId,
  });
}
