import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/platform/local_notifications.dart';

const _pluginChannel = MethodChannel(
  'dexterous.com/flutter/local_notifications',
);

const _notification = AppNotification(
  id: 7,
  channel: NotificationChannel.emergencyAlerts,
  channelName: 'Emergency alerts',
  channelDescription: 'When someone needs help.',
  title: 'Ayesha Khan needs help',
  body: 'They started an emergency.',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<MethodCall> calls;

  setUp(() {
    calls = [];
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_pluginChannel, (call) async {
          calls.add(call);
          return call.method == 'initialize' ? true : null;
        });
  });
  tearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_pluginChannel, null),
  );

  group('PluginLocalNotifications (FR-22, A3.10)', () {
    test('FR-22 shows the notification on the emergency alerts channel, at '
        'the highest importance, with the app\'s status bar icon', () async {
      await PluginLocalNotifications().show(_notification);

      final [initialize, show] = calls;
      expect(initialize.method, 'initialize');
      expect(initialize.arguments, {'defaultIcon': 'ic_notification'});
      expect(show.method, 'show');
      final arguments = show.arguments as Map;
      expect(arguments['id'], 7);
      expect(arguments['title'], 'Ayesha Khan needs help');
      expect(arguments['body'], 'They started an emergency.');
      final android = arguments['platformSpecifics'] as Map;
      expect(android['channelId'], 'emergency_alerts');
      expect(android['channelName'], 'Emergency alerts');
      expect(android['channelDescription'], 'When someone needs help.');
      expect(android['importance'], Importance.max.value);
      expect(android['priority'], Priority.high.value);
    });

    test(
      'A3.10 the plugin is set up once, before the first notification',
      () async {
        final notifications = PluginLocalNotifications();

        await notifications.show(_notification);
        await notifications.show(_notification);

        expect(calls.map((call) => call.method), [
          'initialize',
          'show',
          'show',
        ]);
      },
    );

    test('FR-5 a notification is taken away by its ID', () async {
      await PluginLocalNotifications().cancel(7);

      final [initialize, cancel] = calls;
      expect(initialize.method, 'initialize');
      expect(cancel.method, 'cancel');
      expect((cancel.arguments as Map)['id'], 7);
    });
  });

  group('notificationIdFor (FR-1, FR-5)', () {
    test('FR-1 the same record always has the same ID, which Android '
        'accepts (31 bits)', () {
      const incidentId = '0d6f1b8e-3c51-4a8e-9a43-2f1b7c9e5d10';

      final id = notificationIdFor(incidentId);

      expect(notificationIdFor(incidentId), id);
      expect(id, inInclusiveRange(0, 0x7fffffff));
    });

    test('FR-1 the ID is FNV-1a, so it stays the same in every release', () {
      expect(notificationIdFor(''), 0x811c9dc5 & 0x7fffffff);
      expect(notificationIdFor('a'), 0xe40c292c & 0x7fffffff);
      expect(notificationIdFor('foobar'), 0xbf9cf968 & 0x7fffffff);
    });
  });
}
