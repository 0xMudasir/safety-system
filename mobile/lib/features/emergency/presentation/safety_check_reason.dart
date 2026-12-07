import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/l10n/generated/app_localizations.dart';

/// Why a safety check started, as SCR-12 and its notification say it (FR-5).
String safetyCheckReasonOf(RiskEventReason reason, AppLocalizations l10n) =>
    switch (reason) {
      RiskEventReason.riskThreshold => l10n.safetyCheckRiskThreshold,
      RiskEventReason.routeDeviation => l10n.safetyCheckRouteDeviation,
      RiskEventReason.journeyDelay => l10n.safetyCheckJourneyDelay,
    };
