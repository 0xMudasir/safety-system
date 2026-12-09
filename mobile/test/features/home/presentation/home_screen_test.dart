import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/widgets/app_header.dart';
import 'package:safetysystem/core/widgets/app_navigation_bar.dart';
import 'package:safetysystem/core/widgets/connection_chip.dart';
import 'package:safetysystem/features/contacts/presentation/add_contact_screen.dart';
import 'package:safetysystem/features/contacts/presentation/invitations_screen.dart';
import 'package:safetysystem/features/contacts/presentation/trusted_contacts_screen.dart';
import 'package:safetysystem/features/home/presentation/empty_tab_screen.dart';
import 'package:safetysystem/features/home/presentation/home_screen.dart';
import 'package:safetysystem/features/home/presentation/sos_button.dart';
import 'package:safetysystem/features/journey/presentation/start_journey_screen.dart';
import 'package:safetysystem/features/settings/presentation/settings_screen.dart';

import '../../../support/account_app.dart';
import '../../../support/account_harness.dart';
import '../../../support/contacts_harness.dart';
import '../../../support/fake_clock.dart';

/// 9:30 in the morning on the phone's clock.
final _morning = DateTime(2026, 12, 7, 9, 30);

/// A phone-sized screen: 360 x 780.
void _usePhoneScreen(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(1080, 2340)
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

/// A signed-in, onboarded user on SCR-09 Home.
Future<AccountApp> _openHome(
  WidgetTester tester,
  ContactsHarness contacts, {
  AppLanguage language = AppLanguage.english,
}) async {
  final harness = contacts.account;
  final user = harness.auth.addAccount(
    email: testEmail,
    password: testPassword,
  );
  harness.backend.addProfile(user);
  await harness.confirmOnboardingHere(user.id);
  await harness.service.signIn(email: testEmail, password: testPassword);
  final app = AccountApp(
    tester,
    harness,
    language: language,
    overrides: [
      ...contacts.overrides,
      clockProvider.overrideWithValue(FakeClock(_morning)),
    ],
  );
  await app.start();
  await app.restore();
  return app;
}

Finder get _navigation => find.byType(AppNavigationBar);

AppTab _selectedTab(WidgetTester tester) =>
    tester.widget<AppNavigationBar>(_navigation).selected;

Finder _title(String title) =>
    find.descendant(of: find.byType(AppHeader), matching: find.text(title));

void main() {
  late AccountHarness harness;
  late ContactsHarness contacts;

  setUp(() {
    harness = AccountHarness();
    contacts = ContactsHarness(harness);
  });
  tearDown(() => harness.close());

  group('SCR-09 Home (FR-1, FR-49, UC-02)', () {
    testWidgets('UC-02 Home greets the user by name and shows the SOS button, '
        'its hint and the journey card', (tester) async {
      _usePhoneScreen(tester);
      final app = await _openHome(tester, contacts);
      final l10n = app.l10n;

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text(l10n.greetingMorning), findsOneWidget);
      expect(find.text('Ayesha Khan'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(SosButton),
          matching: find.text(l10n.sosButton),
        ),
        findsOneWidget,
      );
      expect(find.text(l10n.sosHold), findsOneWidget);
      expect(find.text(l10n.sosHint), findsOneWidget);
      expect(find.text(l10n.journeyNone), findsOneWidget);
      expect(find.text(l10n.startJourney), findsOneWidget);
      expect(_selectedTab(tester), AppTab.home);
    });

    testWidgets('FR-49 the chip says Online, then Offline as soon as the '
        'connection drops, and Online again when it is back', (tester) async {
      _usePhoneScreen(tester);
      final app = await _openHome(tester, contacts);
      final l10n = app.l10n;

      expect(find.text(l10n.connectionOnline), findsOneWidget);

      harness.connectivity.disconnect();
      await tester.pumpAndSettle();
      expect(find.text(l10n.connectionOffline), findsOneWidget);
      expect(find.text(l10n.connectionOnline), findsNothing);

      harness.connectivity.connect();
      await tester.pumpAndSettle();
      expect(find.text(l10n.connectionOnline), findsOneWidget);
    });

    testWidgets('FR-49 a connection that cannot be told is shown as unknown', (
      tester,
    ) async {
      _usePhoneScreen(tester);
      final app = await _openHome(tester, contacts);

      harness.connectivity.fail();
      await tester.pumpAndSettle();

      expect(
        tester.widget<ConnectionChip>(find.byType(ConnectionChip)).online,
        isNull,
      );
      expect(find.text(app.l10n.connectionUnknown), findsOneWidget);
    });

    testWidgets('UC-02 UC-05 Start journey opens the Journey tab with SCR-10 '
        'Start journey', (tester) async {
      _usePhoneScreen(tester);
      final app = await _openHome(tester, contacts);

      await app.tapButton(app.l10n.startJourney);

      expect(_selectedTab(tester), AppTab.journey);
      expect(find.byType(StartJourneyScreen), findsOneWidget);
      expect(_title(app.l10n.startJourney), findsOneWidget);
    });
  });

  group('Bottom navigation (SRS 4.5)', () {
    testWidgets('SRS 4.5 each tab opens its main screen, with the bottom '
        'navigation and no back arrow', (tester) async {
      _usePhoneScreen(tester);
      final app = await _openHome(tester, contacts);

      for (final tab in [...AppTab.values.reversed, AppTab.home]) {
        await app.openTab(tab);

        expect(_selectedTab(tester), tab, reason: tab.name);
        expect(
          tester.widget<AppHeader>(find.byType(AppHeader)).onBack,
          isNull,
          reason: tab.name,
        );
      }
    });

    testWidgets('SRS 4.5 the Journey tab opens SCR-10 Start journey, the '
        'Contacts tab SCR-16 Trusted contacts and the Settings tab SCR-26; '
        'the tab not built yet says so', (tester) async {
      _usePhoneScreen(tester);
      final app = await _openHome(tester, contacts);

      await app.openTab(AppTab.journey);
      expect(find.byType(StartJourneyScreen), findsOneWidget);
      await app.openTab(AppTab.contacts);
      expect(find.byType(TrustedContactsScreen), findsOneWidget);
      await app.openTab(AppTab.settings);
      expect(find.byType(SettingsScreen), findsOneWidget);

      await app.openTab(AppTab.incidents);
      expect(
        tester.widget<EmptyTabScreen>(find.byType(EmptyTabScreen)).tab,
        AppTab.incidents,
      );
      expect(find.text(app.l10n.emptyTabTitle), findsOneWidget);
    });

    testWidgets('SRS 4.5 a screen opened from a main screen covers the '
        'navigation, and back returns to the tab', (tester) async {
      _usePhoneScreen(tester);
      final app = await _openHome(tester, contacts);
      final l10n = app.l10n;
      await app.openTab(AppTab.contacts);

      await app.tapButton(l10n.addContact);
      expect(find.byType(AddContactScreen), findsOneWidget);
      expect(_navigation, findsNothing);
      await app.back();
      expect(_selectedTab(tester), AppTab.contacts);

      await app.tap(find.text(l10n.contactsInvitations));
      expect(find.byType(InvitationsScreen), findsOneWidget);
      expect(_navigation, findsNothing);
      expect(await tester.binding.handlePopRoute(), isTrue);
      await tester.pumpAndSettle();
      expect(find.byType(TrustedContactsScreen), findsOneWidget);
      expect(_selectedTab(tester), AppTab.contacts);
    });

    testWidgets("SRS 4.5 the phone's back button on another tab returns to "
        'Home, and leaves the app only from Home', (tester) async {
      _usePhoneScreen(tester);
      final app = await _openHome(tester, contacts);

      for (final tab in [AppTab.journey, AppTab.contacts, AppTab.settings]) {
        await app.openTab(tab);

        expect(await tester.binding.handlePopRoute(), isTrue, reason: tab.name);
        await tester.pumpAndSettle();
        expect(_selectedTab(tester), AppTab.home, reason: tab.name);
        expect(find.byType(HomeScreen), findsOneWidget, reason: tab.name);
      }

      expect(await tester.binding.handlePopRoute(), isFalse);
    });
  });

  group('SCR-09 and the main screens accessibility (UI-3, UI-6, UI-7)', () {
    /// Shows Home, then each tab not built yet and SCR-26 Settings, and
    /// calls [check] on each.
    Future<void> visitEveryScreen(
      WidgetTester tester,
      Future<void> Function() check, {
      AppLanguage language = AppLanguage.english,
    }) async {
      final app = await _openHome(tester, contacts, language: language);
      await check();
      for (final tab in [AppTab.journey, AppTab.incidents, AppTab.settings]) {
        await app.openTab(tab);
        await check();
      }
    }

    testWidgets('UI-7 Home and the other main screens meet the tap target, '
        'label and contrast guidelines', (tester) async {
      _usePhoneScreen(tester);
      final semantics = tester.ensureSemantics();

      await visitEveryScreen(tester, () async {
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      });

      semantics.dispose();
    });

    testWidgets('UI-7 a screen reader reads the SOS button as one item', (
      tester,
    ) async {
      _usePhoneScreen(tester);
      final semantics = tester.ensureSemantics();
      final app = await _openHome(tester, contacts);

      final label = tester
          .getSemantics(find.text(app.l10n.sosButton))
          .getSemanticsData()
          .label;
      expect(label, contains(app.l10n.sosButton));
      expect(label, contains(app.l10n.sosHold));

      semantics.dispose();
    });

    testWidgets(
      'UI-3 UI-7 Home and the other main screens fit a small phone at twice '
      'the text size',
      (tester) async {
        tester.view
          ..physicalSize = const Size(720, 1280)
          ..devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        await visitEveryScreen(tester, () async {
          expect(tester.takeException(), isNull);
        });
      },
    );

    testWidgets('UI-6 Home and the other main screens work in Urdu, right to '
        'left', (tester) async {
      _usePhoneScreen(tester);
      var screens = 0;

      await visitEveryScreen(tester, language: AppLanguage.urdu, () async {
        final screen = tester.element(find.byType(Scaffold).last);
        expect(Directionality.of(screen), TextDirection.rtl);
        expect(tester.takeException(), isNull);
        screens++;
      });

      expect(screens, 4);
    });
  });
}
