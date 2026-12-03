/** SRS 4.4 User.accountStatus. Admins suspend and reactivate accounts (API-28). */
export const AccountStatus = {
  ACTIVE: 'active',
  SUSPENDED: 'suspended',
} as const;
export type AccountStatus = (typeof AccountStatus)[keyof typeof AccountStatus];
