/// The backend's endpoints the app calls, relative to `/api/v1` (SRS 5.3).
abstract final class ApiPath {
  /// API-02 (GET) and API-03 (PUT): the user's own account.
  static const me = '/me';

  /// API-05 (PUT): the onboarding confirmation and the backup choice.
  static const meConsent = '/me/consent';

  /// API-06 (GET): the user's trusted contacts.
  static const contacts = '/contacts';

  /// API-07 (PUT) and API-08 (DELETE): one trusted contact.
  static String contact(String contactId) => '$contacts/$contactId';

  /// API-36 (POST): whose invite a code is (D-031).
  static const invitesPreview = '/invites/preview';

  /// API-09 (POST): accepting an invite.
  static const invitesAccept = '/invites/accept';

  /// API-10 (PUT): one journey's summary.
  static String journey(String journeyId) => '/journeys/$journeyId';

  /// API-11 (PUT): one risk event and its safety-check outcome.
  static String riskEvent(String riskEventId) => '/risk-events/$riskEventId';

  /// API-12 (PUT): one incident.
  static String incident(String incidentId) => '/incidents/$incidentId';

  /// API-13 (PUT): one piece of evidence for an incident.
  static String incidentEvidence(String incidentId, String evidenceId) =>
      '${incident(incidentId)}/evidence/$evidenceId';

  /// API-21 (GET): the emergencies going on now that the user was selected
  /// for, as a trusted contact.
  static const emergencies = '/emergencies';

  /// API-18 (POST): push the alert to the contacts selected for SOS sharing.
  static String incidentAlerts(String incidentId) =>
      '${incident(incidentId)}/alerts';

  /// API-19 (PUT): the status of one SMS alert sent from the phone.
  static String emergencyAlert(String alertId) => '/emergency-alerts/$alertId';
}
