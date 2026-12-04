import { z } from 'zod';
import { ADMIN_MAX_PAGE, TextLimit } from '../../config/constants.ts';
import type { TimePeriod } from '../../core/time-period.ts';
import {
  noParams,
  noQuery,
  requiredText,
  safetyPreferences,
  utcTimestamp,
} from '../../core/validation/request-fields.ts';
import { AccountStatus } from '../users/users.model.ts';

/** The page of a list, counted from 1; the first page when left out. */
const page = z.coerce.number().int().min(1).max(ADMIN_MAX_PAGE).default(1);

/** An optional period: `from` and `to` in ISO 8601 UTC, both included. */
const periodFields = { from: utcTimestamp.optional(), to: utcTimestamp.optional() };

interface PeriodFields {
  readonly from?: Date | undefined;
  readonly to?: Date | undefined;
}

/**
 * A period may not end before it starts; the error names `to`. Checked only once both
 * fields are valid timestamps (zod still runs an object refine after a field format error).
 */
const PERIOD_ORDER_CHECK = {
  path: ['to'],
  when: (payload: { readonly issues: readonly unknown[] }) => payload.issues.length === 0,
};

function fromNotAfterTo(period: PeriodFields): boolean {
  return (
    period.from === undefined ||
    period.to === undefined ||
    period.from.getTime() <= period.to.getTime()
  );
}

function toTimePeriod(period: PeriodFields): TimePeriod {
  return { from: period.from ?? null, to: period.to ?? null };
}

const userParams = z.object({ id: requiredText(TextLimit.USER_ID) });

/** API-27 GET /admin/users: an optional search of names and email addresses, and a page. */
export const listUsersRequest = z.object({
  params: noParams,
  query: z
    .object({ search: requiredText(TextLimit.ADMIN_SEARCH).optional(), page })
    .transform((query) => ({ search: query.search ?? null, page: query.page })),
});
export type ListUsersRequest = z.output<typeof listUsersRequest>;

/** API-28 PATCH /admin/users/{id}: suspend or reactivate the account. */
export const patchUserRequest = z.object({
  params: userParams,
  query: noQuery,
  body: z.object({ accountStatus: z.enum(AccountStatus) }),
});
export type PatchUserRequest = z.output<typeof patchUserRequest>;

/** API-29 DELETE /admin/users/{id}. */
export const deleteUserRequest = z.object({ params: userParams, query: noQuery });
export type DeleteUserRequest = z.output<typeof deleteUserRequest>;

/** API-31 GET /admin/stats: totals over an optional period. */
export const statsRequest = z.object({
  params: noParams,
  query: z.object(periodFields).refine(fromNotAfterTo, PERIOD_ORDER_CHECK).transform(toTimePeriod),
});
export type StatsRequest = z.output<typeof statsRequest>;

/** API-32 GET /admin/security-logs and API-33 GET /admin/activity-log: a period and a page. */
export const logPageRequest = z.object({
  params: noParams,
  query: z
    .object({ ...periodFields, page })
    .refine(fromNotAfterTo, PERIOD_ORDER_CHECK)
    .transform((query) => ({ page: query.page, period: toTimePeriod(query) })),
});
export type LogPageRequest = z.output<typeof logPageRequest>;

/** API-35 PUT /admin/defaults: all four defaults, each within its A5 range (BR-2). */
export const putDefaultsRequest = z.object({
  params: noParams,
  query: noQuery,
  body: safetyPreferences,
});
export type PutDefaultsRequest = z.output<typeof putDefaultsRequest>;
