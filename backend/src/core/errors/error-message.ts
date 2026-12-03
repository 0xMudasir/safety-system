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
  CONTACT_IS_OWN_NUMBER: 'A trusted contact cannot have your own phone number.',
  CONTACT_ALREADY_ADDED: 'This phone number is already one of your trusted contacts.',
  CONTACT_NOT_FOUND: 'No such trusted contact.',
  INVITE_NOT_FOUND: 'No invite has this code.',
  OWN_INVITE: 'You cannot accept your own invite.',
  INVITE_ALREADY_USED: 'This invite has already been used.',
  JOURNEY_NOT_SYNCED: 'Sync the journey of this risk event first (PUT /journeys/{id}).',
  INCIDENT_NOT_FOUND: 'No such incident.',
  EVIDENCE_OF_OTHER_INCIDENT: 'This evidence ID belongs to another incident.',
  CONTACT_NOT_ACTIVE: 'Only an active trusted contact can see an incident.',
  INCIDENT_NOT_SYNCED: 'Sync the incident of this risk event first (PUT /incidents/{id}).',
} as const;
