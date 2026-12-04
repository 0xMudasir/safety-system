import { z } from 'zod';
import { TextLimit } from '../../config/constants.ts';
import { noQuery, utcTimestamp } from '../../core/validation/request-fields.ts';
import { VoiceSessionOutcome } from './voice.model.ts';

/**
 * API-23 PUT /voice-sessions/{id} (FR-28, FR-33, PRV-2). A session never ends before it
 * starts; the database checks the same rule.
 */
export const putVoiceSessionRequest = z.object({
  params: z.object({ id: z.uuid() }),
  query: noQuery,
  body: z
    .object({
      incidentId: z.uuid(),
      startedAt: utcTimestamp,
      endedAt: utcTimestamp.nullable(),
      outcome: z.enum(VoiceSessionOutcome),
    })
    .refine(
      (session) =>
        session.endedAt === null || session.endedAt.getTime() >= session.startedAt.getTime(),
      { path: ['endedAt'] },
    ),
});
export type PutVoiceSessionRequest = z.output<typeof putVoiceSessionRequest>;

/** Signaling `join` and `leave`: the incident whose voice session it is. */
export const voiceSessionPayload = z.object({ incidentId: z.uuid() });

/** The participant a signal is for: the peerId from the `join` acknowledgement or event. */
const signalTarget = {
  incidentId: z.uuid(),
  to: z.string().min(1).max(TextLimit.PEER_ID),
};

/** Signaling `offer` and `answer`: a WebRTC session description for one participant. */
export const sessionDescriptionPayload = z.object({
  ...signalTarget,
  sdp: z.string().min(1).max(TextLimit.SDP),
});

/** Signaling `ice-candidate`: one WebRTC ICE candidate for one participant. */
export const iceCandidatePayload = z.object({
  ...signalTarget,
  candidate: z.object({
    candidate: z.string().max(TextLimit.ICE_CANDIDATE),
    sdpMid: z.string().max(TextLimit.SDP_MID).nullable(),
    sdpMLineIndex: z.int().min(0).nullable(),
  }),
});
