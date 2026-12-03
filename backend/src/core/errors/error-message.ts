/**
 * Messages sent in error bodies. They are written for the developers of the app and the
 * dashboard; the app shows its own localized text to users.
 */
export const ErrorMessage = {
  ROUTE_NOT_FOUND: 'No such endpoint.',
  INVALID_REQUEST_FIELDS: 'The request has missing or invalid fields',
  UNREADABLE_REQUEST: 'The request could not be read.',
  INTERNAL_ERROR: 'An unexpected error occurred.',
  INVALID_TOKEN: 'The sign-in token is missing, invalid or expired.',
  EMAIL_NOT_VERIFIED: 'The email address is not verified yet.',
  ACCOUNT_SUSPENDED: 'This account is suspended.',
  ADMIN_ROLE_REQUIRED: 'This endpoint needs the admin role.',
  NOT_OWN_RECORD: 'This record belongs to another account.',
  PROFILE_REQUIRED: 'Create the profile first (PUT /me).',
} as const;
