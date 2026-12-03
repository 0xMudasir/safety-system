/**
 * Messages sent in error bodies. They are written for the developers of the app and the
 * dashboard; the app shows its own localized text to users.
 */
export const ErrorMessage = {
  ROUTE_NOT_FOUND: 'No such endpoint.',
  INVALID_REQUEST_FIELDS: 'The request has missing or invalid fields',
  UNREADABLE_REQUEST: 'The request could not be read.',
  INTERNAL_ERROR: 'An unexpected error occurred.',
} as const;
