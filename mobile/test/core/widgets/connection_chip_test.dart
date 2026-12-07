import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/l10n/generated/app_localizations.dart';
import 'package:safetysystem/core/widgets/connection_chip.dart';
import 'package:safetysystem/core/widgets/status_chip.dart';

import '../../support/themed_app.dart';

void main() {
  final l10n = lookupAppLocalizations(AppLanguage.english.locale);

  StatusTone toneOf(WidgetTester tester) =>
      tester.widget<StatusChip>(find.byType(StatusChip)).tone;

  group('ConnectionChip (FR-49)', () {
    testWidgets('FR-49 online is green, with the wifi icon', (tester) async {
      await pumpThemed(tester, const ConnectionChip(online: true));

      expect(find.text(l10n.connectionOnline), findsOneWidget);
      expect(find.byIcon(TablerIcons.wifi), findsOneWidget);
      expect(toneOf(tester), StatusTone.positive);
    });

    testWidgets('FR-49 offline is grey, with the wifi crossed out', (
      tester,
    ) async {
      await pumpThemed(tester, const ConnectionChip(online: false));

      expect(find.text(l10n.connectionOffline), findsOneWidget);
      expect(find.byIcon(TablerIcons.wifi_off), findsOneWidget);
      expect(toneOf(tester), StatusTone.neutral);
    });

    testWidgets('FR-49 a connection that cannot be told is shown as unknown', (
      tester,
    ) async {
      await pumpThemed(tester, const ConnectionChip(online: null));

      expect(find.text(l10n.connectionUnknown), findsOneWidget);
      expect(find.byIcon(TablerIcons.help_circle), findsOneWidget);
      expect(toneOf(tester), StatusTone.neutral);
    });
  });
}
