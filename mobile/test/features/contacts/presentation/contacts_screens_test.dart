import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/platform/phone_contacts.dart';
import 'package:safetysystem/core/platform/sms_sender.dart';
import 'package:safetysystem/core/widgets/app_button.dart';
import 'package:safetysystem/core/widgets/app_card.dart';
import 'package:safetysystem/core/widgets/app_navigation_bar.dart';
import 'package:safetysystem/core/widgets/inline_error.dart';
import 'package:safetysystem/features/contacts/domain/trusted_contact.dart';
import 'package:safetysystem/features/contacts/presentation/add_contact_screen.dart';
import 'package:safetysystem/features/contacts/presentation/contact_details_screen.dart';
import 'package:safetysystem/features/contacts/presentation/contact_row.dart';
import 'package:safetysystem/features/contacts/presentation/invitations_screen.dart';
import 'package:safetysystem/features/contacts/presentation/trusted_contacts_screen.dart';

import '../../../support/account_app.dart';
import '../../../support/account_harness.dart';
import '../../../support/contacts_harness.dart';

const _hina = TrustedContact(
  id: 'h-1',
  name: 'Hina',
  phoneNumber: '+923211112222',
  status: ContactStatus.active,
  sosSharing: true,
  voiceAuthorized: false,
);

const _usman = TrustedContact(
  id: 'u-1',
  name: 'Usman',
  phoneNumber: '+923213334444',
  status: ContactStatus.invitePending,
  sosSharing: true,
  voiceAuthorized: false,
  inviteCode: 'K7MP2XQ9',
);

/// A phone-sized screen: 360 x 780.
void _usePhoneScreen(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(1080, 2340)
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

/// A signed-in, onboarded user on SCR-16 Trusted contacts, with [kept] on the
/// phone.
Future<AccountApp> _openContacts(
  WidgetTester tester,
  ContactsHarness contacts, {
  List<TrustedContact> kept = const [],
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
  for (final contact in kept) {
    await contacts.keep(contact);
  }
  final app = AccountApp(
    tester,
    harness,
    language: language,
    overrides: contacts.overrides,
  );
  await app.start();
  await app.restore();
  await app.openTab(AppTab.contacts);
  return app;
}

Finder _row(String name) => find.widgetWithText(ContactRow, name);

Finder _richText(String text) => find.text(text, findRichText: true);

void main() {
  late AccountHarness harness;
  late ContactsHarness contacts;

  setUp(() {
    harness = AccountHarness();
    contacts = ContactsHarness(harness);
  });
  tearDown(() => harness.close());

  group('SCR-16 Trusted contacts (FR-26, FR-52, UC-13, BR-18)', () {
    testWidgets(
      'SCR-16 lists each contact with their status and what they get',
      (tester) async {
        _usePhoneScreen(tester);
        final failed = _usman.copyWith(status: ContactStatus.inviteFailed);
        final app = await _openContacts(
          tester,
          contacts,
          kept: [
            _hina,
            const TrustedContact(
              id: 's-1',
              name: 'Saad',
              phoneNumber: '+923455556666',
              status: ContactStatus.invitePending,
              sosSharing: true,
              voiceAuthorized: false,
            ),
            failed,
          ],
        );
        final l10n = app.l10n;

        expect(find.byType(TrustedContactsScreen), findsOneWidget);
        expect(find.text(l10n.contactsIntro), findsOneWidget);
        expect(
          find.descendant(
            of: _row('Hina'),
            matching: find.text(
              l10n.contactSummary(l10n.contactAlertsOn, l10n.contactVoiceOff),
            ),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: _row('Hina'),
            matching: find.text(l10n.contactActive),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: _row('Saad'),
            matching: _richText(
              l10n.contactSummary(l10n.contactInviteSent, l10n.contactResend),
            ),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: _row('Usman'),
            matching: _richText(
              l10n.contactSummary(
                l10n.contactInviteNotSent,
                l10n.contactResend,
              ),
            ),
          ),
          findsOneWidget,
        );
        expect(find.text(l10n.contactPending), findsNWidgets(2));
        expect(find.text(l10n.contactsInvitations), findsOneWidget);
        expect(find.widgetWithText(AppButton, l10n.addContact), findsOneWidget);
      },
    );

    testWidgets('SCR-16 with no contacts yet, says who to add', (tester) async {
      _usePhoneScreen(tester);
      final app = await _openContacts(tester, contacts);

      expect(find.text(app.l10n.contactsEmpty), findsOneWidget);
      expect(find.byType(AppListCard), findsNothing);
    });

    testWidgets('BR-18 opening SCR-16 shows a contact who accepted as active', (
      tester,
    ) async {
      _usePhoneScreen(tester);
      contacts.backend.contacts[_usman.id] = _usman.copyWith(
        status: ContactStatus.active,
        inviteCode: () => null,
      );
      final app = await _openContacts(tester, contacts, kept: [_usman]);

      expect(
        find.descendant(
          of: _row('Usman'),
          matching: find.text(app.l10n.contactActive),
        ),
        findsOneWidget,
      );
    });
  });

  group('SCR-17 Add contact (FR-52, UC-13 steps 2–5)', () {
    testWidgets(
      'USE-5 UC-13 a contact is added and invited by SMS in three taps',
      (tester) async {
        _usePhoneScreen(tester);
        final app = await _openContacts(tester, contacts);
        final l10n = app.l10n;

        await app.tapButton(l10n.addContact);
        expect(find.byType(AddContactScreen), findsOneWidget);
        expect(find.text(l10n.addContactNote), findsOneWidget);
        final send = find.widgetWithText(AppButton, l10n.addContactSend);
        expect(tester.widget<AppButton>(send).onPressed, isNull);

        await app.tap(find.text('Bilal Ahmed'));
        await app.tapButton(l10n.addContactSend);

        expect(find.byType(TrustedContactsScreen), findsOneWidget);
        expect(find.text(l10n.inviteSentNote('Bilal Ahmed')), findsOneWidget);
        expect(
          find.descendant(
            of: _row('Bilal Ahmed'),
            matching: find.text(l10n.contactPending),
          ),
          findsOneWidget,
        );
        expect(contacts.sms.sent.single.phoneNumber, '+923334567890');
        expect(contacts.sms.sent.single.text, contains('Ayesha Khan'));
      },
    );

    testWidgets('SCR-17 the search narrows the list by name or number', (
      tester,
    ) async {
      _usePhoneScreen(tester);
      final app = await _openContacts(tester, contacts);
      final l10n = app.l10n;
      await app.tapButton(l10n.addContact);

      await app.enter(l10n.addContactSearch, 'fat');
      expect(find.text('Fatima Noor'), findsOneWidget);
      expect(find.text('Amna Tariq'), findsNothing);

      await app.enter(l10n.addContactSearch, '0333');
      expect(find.text('Bilal Ahmed'), findsOneWidget);
      expect(find.text('Fatima Noor'), findsNothing);

      await app.enter(l10n.addContactSearch, 'zzz');
      expect(find.text(l10n.addContactNoMatch), findsOneWidget);
    });

    testWidgets(
      'FR-52 UC-13 E1 the user\'s own number is refused with a message',
      (tester) async {
        _usePhoneScreen(tester);
        contacts.phoneContacts.contacts.add(
          const PhoneContact(name: 'My number', phoneNumber: '0300 1234567'),
        );
        final app = await _openContacts(tester, contacts);
        final l10n = app.l10n;
        await app.tapButton(l10n.addContact);

        await app.tap(find.text('My number'));
        await app.tapButton(l10n.addContactSend);

        expect(find.byType(AddContactScreen), findsOneWidget);
        expect(
          find.widgetWithText(InlineError, l10n.errorContactOwnNumber),
          findsOneWidget,
        );
        expect(contacts.sms.sent, isEmpty);
      },
    );

    testWidgets(
      'FR-52 UC-13 E1 a contact already added is refused with a message',
      (tester) async {
        _usePhoneScreen(tester);
        contacts.phoneContacts.contacts.add(
          const PhoneContact(name: 'Hina', phoneNumber: '0321 1112222'),
        );
        final app = await _openContacts(tester, contacts, kept: [_hina]);
        final l10n = app.l10n;
        await app.tapButton(l10n.addContact);

        await app.tap(find.text('0321 1112222'));
        await app.tapButton(l10n.addContactSend);

        expect(
          find.widgetWithText(InlineError, l10n.errorContactAlreadyAdded),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'FR-52 when the phone contacts can\'t be read, the user is told',
      (tester) async {
        _usePhoneScreen(tester);
        contacts.phoneContacts.unreadable = true;
        final app = await _openContacts(tester, contacts);

        await app.tapButton(app.l10n.addContact);

        expect(
          find.widgetWithText(
            InlineError,
            app.l10n.errorPhoneContactsUnreadable,
          ),
          findsOneWidget,
        );
      },
    );
  });

  group('Resend (FR-52, UC-13 E2)', () {
    testWidgets(
      'UC-13 E2 an invite that could not be sent is said so, and Resend sends it',
      (tester) async {
        _usePhoneScreen(tester);
        contacts.sms.outcome = SmsOutcome.failed;
        final app = await _openContacts(tester, contacts);
        final l10n = app.l10n;
        await app.tapButton(l10n.addContact);
        await app.tap(find.text('Bilal Ahmed'));
        await app.tapButton(l10n.addContactSend);

        expect(
          find.text(l10n.inviteNotSentNote('Bilal Ahmed')),
          findsOneWidget,
        );

        contacts.sms.outcome = SmsOutcome.sent;
        await app.tap(
          _richText(
            l10n.contactSummary(l10n.contactInviteNotSent, l10n.contactResend),
          ),
        );

        expect(find.text(l10n.inviteSentNote('Bilal Ahmed')), findsOneWidget);
        expect(
          _richText(
            l10n.contactSummary(l10n.contactInviteSent, l10n.contactResend),
          ),
          findsOneWidget,
        );
        expect(contacts.sms.sent, hasLength(2));
      },
    );

    testWidgets(
      'UC-13 4a an invite added offline asks for a connection on Resend',
      (tester) async {
        _usePhoneScreen(tester);
        contacts.backend.unreachable = true;
        final app = await _openContacts(tester, contacts);
        final l10n = app.l10n;
        await app.tapButton(l10n.addContact);
        await app.tap(find.text('Bilal Ahmed'));
        await app.tapButton(l10n.addContactSend);

        await app.tap(
          _richText(
            l10n.contactSummary(l10n.contactInviteNotSent, l10n.contactResend),
          ),
        );

        expect(
          find.widgetWithText(InlineError, l10n.errorNoConnection),
          findsOneWidget,
        );
        expect(contacts.sync.puts, hasLength(1));
      },
    );

    testWidgets('UI-7 screen readers offer Resend as an action of the row', (
      tester,
    ) async {
      _usePhoneScreen(tester);
      final semantics = tester.ensureSemantics();
      final app = await _openContacts(tester, contacts, kept: [_usman]);

      final row = tester.getSemantics(find.text('Usman')).getSemanticsData();
      expect(row.customSemanticsActionIds, isNotEmpty);
      expect(row.label, contains(app.l10n.contactPending));
      semantics.dispose();
    });
  });

  group('SCR-18 Contact details (FR-30, FR-52, UC-13 2a, 2b)', () {
    testWidgets(
      'UC-13 2a BR-7 FR-30 the switches change what the contact gets',
      (tester) async {
        _usePhoneScreen(tester);
        final app = await _openContacts(tester, contacts, kept: [_hina]);
        final l10n = app.l10n;

        await app.tap(_row('Hina'));
        expect(find.byType(ContactDetailsScreen), findsOneWidget);
        expect(find.text('+92 321 1112222'), findsOneWidget);
        expect(find.text(l10n.contactActive), findsOneWidget);

        await app.tap(find.text(l10n.contactSosVoice));
        await app.tap(find.text(l10n.contactSosAlerts));

        expect(contacts.sync.puts.last.voiceAuthorized, isTrue);
        expect(contacts.sync.puts.last.sosSharing, isFalse);
        await app.back();
        expect(
          find.text(
            l10n.contactSummary(l10n.contactAlertsOff, l10n.contactVoiceOn),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('UC-13 2b removing a contact asks first, then removes them', (
      tester,
    ) async {
      _usePhoneScreen(tester);
      final app = await _openContacts(tester, contacts, kept: [_hina]);
      final l10n = app.l10n;
      await app.tap(_row('Hina'));

      await app.tapButton(l10n.contactRemove);
      expect(find.text(l10n.contactRemoveTitle('Hina')), findsOneWidget);
      await app.tapButton(l10n.cancel);
      expect(find.byType(ContactDetailsScreen), findsOneWidget);
      expect(contacts.sync.removals, isEmpty);

      await app.tapButton(l10n.contactRemove);
      await app.tapButton(l10n.contactRemoveConfirm);

      expect(find.byType(TrustedContactsScreen), findsOneWidget);
      expect(_row('Hina'), findsNothing);
      expect(contacts.sync.removals, ['h-1']);
      expect(await contacts.kept(), isEmpty);
    });
  });

  group('SCR-19 Invitations (FR-52, UC-13 step 6, BR-18)', () {
    testWidgets(
      'UC-13 step 6 the invited person sees who invited them, then accepts',
      (tester) async {
        _usePhoneScreen(tester);
        contacts.backend.invites['K7MP2XQ9'] = 'Zara Ali';
        final app = await _openContacts(tester, contacts);
        final l10n = app.l10n;

        await app.tap(find.text(l10n.contactsInvitations));
        expect(find.byType(InvitationsScreen), findsOneWidget);
        await app.enter(l10n.invitationCode, 'k7mp 2xq9');
        await app.tapButton(l10n.invitationShow);

        expect(find.text('Zara Ali'), findsOneWidget);
        for (final line in [
          l10n.invitationWants,
          l10n.invitationAlerts,
          l10n.invitationVoice,
          l10n.invitationIncidents,
        ]) {
          expect(find.text(line), findsOneWidget);
        }

        await app.tapButton(l10n.invitationAccept);

        expect(find.text(l10n.invitationAccepted('Zara Ali')), findsOneWidget);
        expect(contacts.backend.accepted, ['K7MP2XQ9']);
        expect(
          find.widgetWithText(AppButton, l10n.invitationAccept),
          findsNothing,
        );
      },
    );

    testWidgets(
      'A5.10 a code that cannot be an invite is pointed out under the field',
      (tester) async {
        _usePhoneScreen(tester);
        final app = await _openContacts(tester, contacts);
        final l10n = app.l10n;
        await app.tap(find.text(l10n.contactsInvitations));

        await app.enter(l10n.invitationCode, 'abc');
        await app.tapButton(l10n.invitationShow);

        expect(
          find.text(l10n.errorInviteCodeInvalid(AppConstants.inviteCodeLength)),
          findsOneWidget,
        );
        expect(contacts.backend.previewed, isEmpty);
      },
    );

    testWidgets('API-36 a code without an open invite says what to do', (
      tester,
    ) async {
      _usePhoneScreen(tester);
      final app = await _openContacts(tester, contacts);
      final l10n = app.l10n;
      await app.tap(find.text(l10n.contactsInvitations));

      await app.enter(l10n.invitationCode, 'K7MP2XQ9');
      await app.tapButton(l10n.invitationShow);

      expect(
        find.widgetWithText(InlineError, l10n.errorInviteUnknown),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(AppButton, l10n.invitationAccept),
        findsNothing,
      );
    });

    testWidgets('BR-18 a changed code must be looked at again before Accept', (
      tester,
    ) async {
      _usePhoneScreen(tester);
      contacts.backend.invites['K7MP2XQ9'] = 'Zara Ali';
      final app = await _openContacts(tester, contacts);
      final l10n = app.l10n;
      await app.tap(find.text(l10n.contactsInvitations));
      await app.enter(l10n.invitationCode, 'K7MP2XQ9');
      await app.tapButton(l10n.invitationShow);

      await app.enter(l10n.invitationCode, 'K7MP2XQ8');

      expect(find.text('Zara Ali'), findsNothing);
      expect(
        find.widgetWithText(AppButton, l10n.invitationAccept),
        findsNothing,
      );
      expect(
        find.widgetWithText(AppButton, l10n.invitationShow),
        findsOneWidget,
      );
    });
  });

  group('SCR-16 to SCR-19 accessibility (UI-3, UI-6, UI-7)', () {
    /// Shows each contact screen in turn and calls [check] on it.
    Future<void> visitEveryScreen(
      WidgetTester tester,
      Future<void> Function() check, {
      AppLanguage language = AppLanguage.english,
    }) async {
      contacts.backend.invites['K7MP2XQ9'] = 'Zara Ali';
      final app = await _openContacts(
        tester,
        contacts,
        kept: [_hina, _usman],
        language: language,
      );
      final l10n = app.l10n;
      await check();

      await app.tapButton(l10n.addContact);
      await app.tap(find.text('Bilal Ahmed'));
      await check();
      await app.back();

      await app.tap(_row('Hina'));
      await check();
      await app.back();

      await app.tap(find.text(l10n.contactsInvitations));
      await app.enter(l10n.invitationCode, 'K7MP2XQ9');
      await app.tapButton(l10n.invitationShow);
      await check();
    }

    testWidgets('UI-7 SCR-16 to SCR-19 meet the tap target, label and '
        'contrast guidelines', (tester) async {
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

    testWidgets(
      'UI-3 UI-7 SCR-16 to SCR-19 fit a small phone at twice the text size',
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

    testWidgets('UI-6 SCR-16 to SCR-19 work in Urdu, right to left', (
      tester,
    ) async {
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
