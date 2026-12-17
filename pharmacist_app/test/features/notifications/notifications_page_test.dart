import 'dart:async';
import 'dart:io';
import 'dart:ui' show SemanticsAction, Tristate;

import 'package:flutter_notification_kit/flutter_notification_kit.dart';
import 'package:flutter_notification_kit/src/data/notification_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacist_app/app/di/service_locator.dart';
import 'package:pharmacist_app/core/localization/app_localization_config.dart';
import 'package:pharmacist_app/core/logging/app_logger.dart';
import 'package:pharmacist_app/core/presentation/widgets/widgets.dart';
import 'package:pharmacist_app/core/theme/tokens/tokens.dart';
import 'package:pharmacist_app/features/notifications/data/mock_notification_remote_data_source.dart';
import 'package:pharmacist_app/features/notifications/presentation/pages/notifications_page.dart';
import 'package:pharmacist_app/features/notifications/presentation/widgets/notification_tile.dart';

import '../../support/test_harness.dart';

final class _MemoryLocalDataSource implements NotificationLocalDataSource {
  List<AppNotification> items = <AppNotification>[];

  @override
  Future<List<AppNotification>> readAll() async => List.of(items);

  @override
  Future<void> writeAll(List<AppNotification> notifications) async {
    items = List.of(notifications);
  }

  @override
  Future<void> markAsRead(String id) async {
    items = <AppNotification>[
      for (final item in items)
        item.id == id ? item.copyWith(isRead: true) : item,
    ];
  }

  @override
  Future<void> clear() async => items = <AppNotification>[];
}

final class _GatedMarkLocal implements NotificationLocalDataSource {
  final Completer<void> markGate = Completer<void>();
  bool markStarted = false;
  List<AppNotification> items = <AppNotification>[];

  @override
  Future<List<AppNotification>> readAll() async => List.of(items);

  @override
  Future<void> writeAll(List<AppNotification> notifications) async {
    items = List.of(notifications);
  }

  @override
  Future<void> markAsRead(String id) async {
    markStarted = true;
    await markGate.future;
  }

  @override
  Future<void> clear() async => items = <AppNotification>[];
}

final class _FailingMarkLocalDataSource implements NotificationLocalDataSource {
  List<AppNotification> items = <AppNotification>[];

  @override
  Future<List<AppNotification>> readAll() async => List.of(items);

  @override
  Future<void> writeAll(List<AppNotification> notifications) async {
    items = List.of(notifications);
  }

  @override
  Future<void> markAsRead(String id) async {
    throw StateError('cache write failed');
  }

  @override
  Future<void> clear() async => items = <AppNotification>[];
}

final class _BulkRemote implements NotificationRemoteDataSource {
  _BulkRemote(this.count);

  final int count;

  @override
  Future<List<AppNotification>> fetchNotifications() async => <AppNotification>[
    for (var i = 0; i < count; i++)
      AppNotification(
        id: 'bulk-$i',
        title: 'Item $i',
        body: 'Body $i',
        type: 'system_alert',
        createdAt: DateTime.utc(2026, 12, 14, 9),
      ),
  ];
}

final class _EmptyRemote implements NotificationRemoteDataSource {
  @override
  Future<List<AppNotification>> fetchNotifications() async =>
      const <AppNotification>[];
}

/// Never answers until the test completes [gate], so loading stays on screen.
final class _PendingRemote implements NotificationRemoteDataSource {
  final Completer<List<AppNotification>> gate =
      Completer<List<AppNotification>>();

  @override
  Future<List<AppNotification>> fetchNotifications() => gate.future;
}

/// Fails the repository's three attempts, then stays pending on retry.
final class _FailThenPendingRemote implements NotificationRemoteDataSource {
  final Completer<List<AppNotification>> gate =
      Completer<List<AppNotification>>();
  int calls = 0;

  @override
  Future<List<AppNotification>> fetchNotifications() async {
    calls++;
    if (calls <= 3) {
      throw const SocketException('network down');
    }
    return gate.future;
  }
}

final class _FakeNotificationService implements LocalNotificationService {
  _FakeNotificationService(this.status);

  NotificationPermissionStatus status;
  int requestCalls = 0;
  int settingsCalls = 0;
  NotificationPermissionStatus requestResult =
      NotificationPermissionStatus.granted;
  bool permissionStatusThrows = false;
  bool requestThrows = false;
  bool settingsThrows = false;
  bool settingsResult = true;

  @override
  Future<NotificationPermissionStatus> permissionStatus() async {
    if (permissionStatusThrows) {
      throw StateError('permission check unavailable');
    }
    return status;
  }

  @override
  Future<NotificationPermissionStatus> requestPermission() async {
    requestCalls++;
    if (requestThrows) {
      throw StateError('permission request unavailable');
    }
    status = requestResult;
    return status;
  }

  @override
  Future<bool> openNotificationSettings() async {
    settingsCalls++;
    if (settingsThrows) {
      throw StateError('settings unavailable');
    }
    return settingsResult;
  }

  @override
  Future<void> initialize() async {}

  @override
  bool get isInitialized => true;

  @override
  bool get schedulingEnabled => false;

  @override
  Stream<NotificationLink> get links => const Stream<NotificationLink>.empty();

  @override
  Future<NotificationLink?> initialLink() async => null;

  @override
  Future<void> show(AppNotification notification, {int? badgeNumber}) async {}

  @override
  Future<void> schedule(
    ScheduledAppNotification scheduled, {
    bool requireExactAlarm = true,
  }) async {}

  @override
  Future<void> cancel(int notificationId) async {}

  @override
  Future<void> cancelAll() async {}

  @override
  Future<List<int>> pendingNotificationIds() async => const <int>[];

  @override
  Future<bool> canScheduleExactNotifications() async => false;

  @override
  Future<bool> requestExactAlarmsPermission() async => false;

  @override
  Future<void> dispose() async {}
}

final class _FakeAppLogger implements AppLogger {
  final List<String> warnings = <String>[];

  @override
  void debug(String message, {Object? context}) {}

  @override
  void info(String message, {Object? context}) {}

  @override
  void warning(String message, {Object? error, StackTrace? stackTrace}) {
    warnings.add(message);
  }

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {}
}

NotificationsCubit _cubitFor(
  NotificationRemoteDataSource remote, {
  NotificationLocalDataSource? local,
}) {
  final repository = NotificationRepositoryImpl(
    remote: remote,
    local: local ?? _MemoryLocalDataSource(),
    retryDelay: (_) async {},
  );
  return NotificationsCubit(
    getNotifications: GetNotifications(repository),
    markAsRead: MarkAsRead(repository),
  );
}

Finder _chip(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(InkWell));

Finder _chipCount(String label, String count) =>
    find.descendant(of: _chip(label), matching: find.text(count));

Color? _textColor(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style?.color;

Color? _chipCountColor(WidgetTester tester, String label, String count) =>
    tester.widget<Text>(_chipCount(label, count)).style?.color;

/// Matches the old orange unread badge fill, not the circular unread dot on a
/// tile.
bool _isLegacyUnreadBadgeFill(Widget widget) {
  if (widget is! Container) {
    return false;
  }
  final decoration = widget.decoration;
  return decoration is BoxDecoration &&
      decoration.color == AppColors.actionSecondary &&
      decoration.shape != BoxShape.circle;
}

/// The two decorated containers inside a chip: the painted pill first, then
/// the count capsule.
List<Container> _chipLayers(WidgetTester tester, String label) => tester
    .widgetList<Container>(
      find.descendant(
        of: _chip(label),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Container &&
              widget.decoration is BoxDecoration &&
              (widget.decoration! as BoxDecoration).borderRadius ==
                  AppRadius.pill,
        ),
      ),
    )
    .toList();

/// Four items across today and yesterday, half unread and half read.
List<AppNotification> _mixedReadItems(DateTime now) => <AppNotification>[
  AppNotification(
    id: 'unread-today',
    title: 'Unread today',
    body: 'Unread item from today.',
    type: 'system_alert',
    createdAt: now.subtract(const Duration(hours: 1)),
  ),
  AppNotification(
    id: 'read-today',
    title: 'Read today',
    body: 'Read item from today.',
    type: 'system_alert',
    createdAt: now.subtract(const Duration(hours: 2)),
    isRead: true,
  ),
  AppNotification(
    id: 'unread-yesterday',
    title: 'Unread yesterday',
    body: 'Unread item from yesterday.',
    type: 'system_alert',
    createdAt: now.subtract(const Duration(days: 1)),
  ),
  AppNotification(
    id: 'read-yesterday',
    title: 'Read yesterday',
    body: 'Read item from yesterday.',
    type: 'system_alert',
    createdAt: now.subtract(const Duration(days: 1, hours: 2)),
    isRead: true,
  ),
];

void main() {
  group('NotificationsPage', () {
    testWidgets('shows the seeded list with filter chips and inbox totals', (
      tester,
    ) async {
      final cubit = _cubitFor(MockPharmacistNotificationRemoteDataSource());
      final service = _FakeNotificationService(
        NotificationPermissionStatus.granted,
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(
        testHarness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = await loadLocalizations(const Locale('ar'));
      expect(find.byType(NotificationTile), findsWidgets);
      expect(find.text(l10n.notificationsTitle), findsOneWidget);

      // Six seeded items: three unread and three read.
      expect(_chipCount(l10n.notificationsFilterAll, '6'), findsOneWidget);
      expect(_chipCount(l10n.notificationsFilterUnread, '3'), findsOneWidget);
      expect(_chipCount(l10n.notificationsFilterRead, '3'), findsOneWidget);
      expect(
        _textColor(tester, l10n.notificationsFilterAll),
        AppColors.textOnDark,
      );
      expect(
        _textColor(tester, l10n.notificationsFilterUnread),
        AppColors.textAccent,
      );
      expect(
        _textColor(tester, l10n.notificationsFilterRead),
        AppColors.textAccent,
      );
      expect(
        _chipCountColor(tester, l10n.notificationsFilterAll, '6'),
        AppColors.textOnDark,
      );
      expect(
        _chipCountColor(tester, l10n.notificationsFilterUnread, '3'),
        AppColors.textAccent,
      );
      expect(
        _chipCountColor(tester, l10n.notificationsFilterRead, '3'),
        AppColors.textAccent,
      );
      // The unread count lives in the Unread chip, not in the removed orange
      // badge beside the list.
      expect(find.byWidgetPredicate(_isLegacyUnreadBadgeFill), findsNothing);
    });

    testWidgets('tapping a notification marks it read and opens its route', (
      tester,
    ) async {
      final cubit = _cubitFor(MockPharmacistNotificationRemoteDataSource());
      final service = _FakeNotificationService(
        NotificationPermissionStatus.granted,
      );
      final opened = <String>[];
      addTearDown(cubit.close);

      await tester.pumpWidget(
        testHarness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: opened.add,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('طلب روشتة جديد'));
      await tester.pumpAndSettle();

      final l10n = await loadLocalizations(const Locale('ar'));
      expect(opened, <String>['/requests/req-001']);
      expect(_chipCount(l10n.notificationsFilterAll, '6'), findsOneWidget);
      expect(_chipCount(l10n.notificationsFilterUnread, '2'), findsOneWidget);
      expect(_chipCount(l10n.notificationsFilterRead, '4'), findsOneWidget);
    });

    testWidgets('an unknown type never navigates', (tester) async {
      final remote = _UnknownRemote();
      final cubit = _cubitFor(remote);
      final service = _FakeNotificationService(
        NotificationPermissionStatus.granted,
      );
      final opened = <String>[];
      addTearDown(cubit.close);

      await tester.pumpWidget(
        testHarness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: opened.add,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.textContaining('رسالة غامضة'));
      await tester.pumpAndSettle();

      expect(opened, isEmpty);
    });

    testWidgets('shows the empty state', (tester) async {
      final cubit = _cubitFor(_EmptyRemote());
      final service = _FakeNotificationService(
        NotificationPermissionStatus.granted,
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(
        testHarness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = await loadLocalizations(const Locale('ar'));
      expect(find.text(l10n.notificationsEmptyTitle), findsOneWidget);
    });

    testWidgets('shows the error state with a retry that reloads', (
      tester,
    ) async {
      final cubit = _cubitFor(
        MockPharmacistNotificationRemoteDataSource(simulateFailure: true),
      );
      final service = _FakeNotificationService(
        NotificationPermissionStatus.granted,
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(
        testHarness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = await loadLocalizations(const Locale('ar'));
      expect(find.text(l10n.actionRetry), findsOneWidget);
      expect(find.text(l10n.notificationsLoadErrorMessage), findsOneWidget);
      expect(find.text('Could not load notifications.'), findsNothing);
      // Counts are unknown on error, so the chips stay hidden.
      expect(find.text(l10n.notificationsFilterAll), findsNothing);

      await tester.tap(find.text(l10n.actionRetry));
      await tester.pumpAndSettle();

      // Still failing, so the retry is offered again rather than a list.
      expect(find.text(l10n.actionRetry), findsOneWidget);
      expect(find.byType(NotificationTile), findsNothing);
    });

    testWidgets('permission banner is neutral and requests on tap', (
      tester,
    ) async {
      final cubit = _cubitFor(MockPharmacistNotificationRemoteDataSource());
      final service = _FakeNotificationService(
        NotificationPermissionStatus.denied,
      )..requestResult = NotificationPermissionStatus.granted;
      addTearDown(cubit.close);

      await tester.pumpWidget(
        testHarness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = await loadLocalizations(const Locale('ar'));
      expect(find.text(l10n.notificationsPermissionMessage), findsOneWidget);
      expect(service.requestCalls, 0);

      // The permission banner stays above the fixed chip row, which sits
      // directly above the list.
      final bannerTop = tester
          .getTopLeft(find.text(l10n.notificationsPermissionMessage))
          .dy;
      final chipsTop = tester
          .getTopLeft(find.text(l10n.notificationsFilterAll))
          .dy;
      final listTop = tester.getTopLeft(find.byType(NotificationTile).first).dy;
      expect(bannerTop, lessThan(chipsTop));
      expect(chipsTop, lessThan(listTop));

      await tester.tap(find.text(l10n.notificationsPermissionAction));
      await tester.pumpAndSettle();

      expect(service.requestCalls, 1);
      expect(find.text(l10n.notificationsPermissionMessage), findsNothing);
      expect(find.text(l10n.notificationsFilterAll), findsOneWidget);
    });

    testWidgets('a permanently denied result opens settings on the next tap', (
      tester,
    ) async {
      final cubit = _cubitFor(MockPharmacistNotificationRemoteDataSource());
      final service = _FakeNotificationService(
        NotificationPermissionStatus.denied,
      )..requestResult = NotificationPermissionStatus.permanentlyDenied;
      addTearDown(cubit.close);

      await tester.pumpWidget(
        testHarness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = await loadLocalizations(const Locale('ar'));
      await tester.tap(find.text(l10n.notificationsPermissionAction));
      await tester.pumpAndSettle();

      // The banner copy never claims a permanent denial.
      expect(find.text(l10n.notificationsPermissionMessage), findsOneWidget);
      expect(find.text(l10n.permissionOpenSettings), findsOneWidget);

      await tester.tap(find.text(l10n.permissionOpenSettings));
      await tester.pumpAndSettle();

      expect(service.settingsCalls, 1);
    });

    testWidgets('a stale list shows the saved-copy indicator', (tester) async {
      final local = _MemoryLocalDataSource()
        ..items = <AppNotification>[
          AppNotification(
            id: 'cached-001',
            title: 'رسالة محفوظة',
            body: 'محفوظة من قبل.',
            type: 'system_alert',
            createdAt: DateTime.utc(2026, 12, 14, 8),
          ),
        ];
      final cubit = _cubitFor(
        MockPharmacistNotificationRemoteDataSource(simulateFailure: true),
        local: local,
      );
      final service = _FakeNotificationService(
        NotificationPermissionStatus.granted,
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(
        testHarness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = await loadLocalizations(const Locale('ar'));
      expect(find.text(l10n.notificationsStaleMessage), findsOneWidget);
      expect(find.text('رسالة محفوظة'), findsOneWidget);
      // The stale banner sits above the fixed chip row.
      expect(
        tester.getTopLeft(find.text(l10n.notificationsStaleMessage)).dy,
        lessThan(tester.getTopLeft(find.text(l10n.notificationsFilterAll)).dy),
      );
      expect(_chipCount(l10n.notificationsFilterAll, '1'), findsOneWidget);
      expect(_chipCount(l10n.notificationsFilterUnread, '1'), findsOneWidget);
      expect(_chipCount(l10n.notificationsFilterRead, '0'), findsOneWidget);
    });

    testWidgets('a fresh list shows no stale indicator', (tester) async {
      final cubit = _cubitFor(MockPharmacistNotificationRemoteDataSource());
      final service = _FakeNotificationService(
        NotificationPermissionStatus.granted,
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(
        testHarness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = await loadLocalizations(const Locale('ar'));
      expect(find.text(l10n.notificationsStaleMessage), findsNothing);
      expect(find.byType(NotificationTile), findsWidgets);
    });

    testWidgets('a failing permission check is logged and stays hidden', (
      tester,
    ) async {
      final logger = _FakeAppLogger();
      serviceLocator.registerSingleton<AppLogger>(logger);
      addTearDown(() => serviceLocator.unregister<AppLogger>());

      final cubit = _cubitFor(MockPharmacistNotificationRemoteDataSource());
      final service = _FakeNotificationService(
        NotificationPermissionStatus.granted,
      )..permissionStatusThrows = true;
      addTearDown(cubit.close);

      await tester.pumpWidget(
        testHarness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = await loadLocalizations(const Locale('ar'));
      expect(find.text(l10n.notificationsPermissionMessage), findsNothing);
      expect(find.byType(NotificationTile), findsWidgets);
      expect(
        logger.warnings.join('\n'),
        contains('Notification permission check failed'),
      );
    });

    testWidgets('navigation does not wait for a failing mark as read', (
      tester,
    ) async {
      final local = _GatedMarkLocal();
      final cubit = _cubitFor(
        MockPharmacistNotificationRemoteDataSource(),
        local: local,
      );
      final service = _FakeNotificationService(
        NotificationPermissionStatus.granted,
      );
      final opened = <String>[];
      addTearDown(cubit.close);

      await tester.pumpWidget(
        testHarness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: opened.add,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('طلب روشتة جديد'));
      await tester.pump();

      // The route opened while the write was still pending.
      expect(local.markStarted, isTrue);
      expect(opened, <String>['/requests/req-001']);

      local.markGate.completeError(StateError('cache write failed'));
      await tester.pumpAndSettle();

      // The failure surfaces on the inbox instead of being swallowed.
      final l10n = await loadLocalizations(const Locale('ar'));
      expect(find.text(l10n.notificationsMarkReadErrorMessage), findsOneWidget);
      expect(_chipCount(l10n.notificationsFilterAll, '6'), findsOneWidget);
      expect(_chipCount(l10n.notificationsFilterUnread, '3'), findsOneWidget);
      expect(_chipCount(l10n.notificationsFilterRead, '3'), findsOneWidget);
    });

    testWidgets('the filter counts cap at 99+ above ninety nine', (
      tester,
    ) async {
      final cubit = _cubitFor(_BulkRemote(100));
      final service = _FakeNotificationService(
        NotificationPermissionStatus.granted,
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(
        testHarness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = await loadLocalizations(const Locale('ar'));
      expect(_chipCount(l10n.notificationsFilterAll, '99+'), findsOneWidget);
      expect(_chipCount(l10n.notificationsFilterUnread, '99+'), findsOneWidget);
      expect(_chipCount(l10n.notificationsFilterRead, '0'), findsOneWidget);
      expect(find.text('99+'), findsNWidgets(2));
    });

    testWidgets('the filter counts show the exact count at ninety nine', (
      tester,
    ) async {
      final cubit = _cubitFor(_BulkRemote(99));
      final service = _FakeNotificationService(
        NotificationPermissionStatus.granted,
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(
        testHarness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = await loadLocalizations(const Locale('ar'));
      expect(_chipCount(l10n.notificationsFilterAll, '99'), findsOneWidget);
      expect(_chipCount(l10n.notificationsFilterUnread, '99'), findsOneWidget);
      expect(_chipCount(l10n.notificationsFilterRead, '0'), findsOneWidget);
      expect(find.text('99'), findsNWidgets(2));
      expect(find.text('99+'), findsNothing);
    });

    testWidgets('a mark as read failure shows its banner', (tester) async {
      final cubit = _cubitFor(
        MockPharmacistNotificationRemoteDataSource(),
        local: _FailingMarkLocalDataSource(),
      );
      final service = _FakeNotificationService(
        NotificationPermissionStatus.granted,
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(
        testHarness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('طلب روشتة جديد'));
      await tester.pumpAndSettle();

      // Still unread: the chip counts did not move, and the banner stays
      // above the chips.
      final l10n = await loadLocalizations(const Locale('ar'));
      expect(find.text(l10n.notificationsMarkReadErrorMessage), findsOneWidget);
      expect(
        find.text('Could not mark the notification as read.'),
        findsNothing,
      );
      expect(
        tester.getTopLeft(find.text(l10n.notificationsMarkReadErrorMessage)).dy,
        lessThan(tester.getTopLeft(find.text(l10n.notificationsFilterAll)).dy),
      );
      expect(_chipCount(l10n.notificationsFilterAll, '6'), findsOneWidget);
      expect(_chipCount(l10n.notificationsFilterUnread, '3'), findsOneWidget);
      expect(_chipCount(l10n.notificationsFilterRead, '3'), findsOneWidget);
    });

    testWidgets('a passive permanent denial offers settings only', (
      tester,
    ) async {
      final cubit = _cubitFor(MockPharmacistNotificationRemoteDataSource());
      final service = _FakeNotificationService(
        NotificationPermissionStatus.permanentlyDenied,
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(
        testHarness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = await loadLocalizations(const Locale('ar'));
      expect(find.text(l10n.permissionOpenSettings), findsOneWidget);
      expect(service.requestCalls, 0);

      await tester.tap(find.text(l10n.permissionOpenSettings));
      await tester.pumpAndSettle();

      expect(service.settingsCalls, 1);
      expect(service.requestCalls, 0);
    });

    testWidgets('returning to the app re-checks the permission', (
      tester,
    ) async {
      final cubit = _cubitFor(MockPharmacistNotificationRemoteDataSource());
      final service = _FakeNotificationService(
        NotificationPermissionStatus.denied,
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(
        testHarness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = await loadLocalizations(const Locale('ar'));
      expect(find.text(l10n.notificationsPermissionMessage), findsOneWidget);

      service.status = NotificationPermissionStatus.granted;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      expect(find.text(l10n.notificationsPermissionMessage), findsNothing);
      expect(find.text(l10n.notificationsPermissionAction), findsNothing);
    });

    testWidgets('a failing permission request is logged and keeps the banner', (
      tester,
    ) async {
      final logger = _FakeAppLogger();
      serviceLocator.registerSingleton<AppLogger>(logger);
      addTearDown(() => serviceLocator.unregister<AppLogger>());

      final cubit = _cubitFor(MockPharmacistNotificationRemoteDataSource());
      final service = _FakeNotificationService(
        NotificationPermissionStatus.denied,
      )..requestThrows = true;
      addTearDown(cubit.close);

      await tester.pumpWidget(
        testHarness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = await loadLocalizations(const Locale('ar'));
      await tester.tap(find.text(l10n.notificationsPermissionAction));
      await tester.pumpAndSettle();

      expect(logger.warnings, isNotEmpty);
      expect(find.text(l10n.notificationsPermissionMessage), findsOneWidget);
    });

    testWidgets('opening settings returning false is logged', (tester) async {
      final logger = _FakeAppLogger();
      serviceLocator.registerSingleton<AppLogger>(logger);
      addTearDown(() => serviceLocator.unregister<AppLogger>());

      final cubit = _cubitFor(MockPharmacistNotificationRemoteDataSource());
      final service = _FakeNotificationService(
        NotificationPermissionStatus.permanentlyDenied,
      )..settingsResult = false;
      addTearDown(cubit.close);

      await tester.pumpWidget(
        testHarness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = await loadLocalizations(const Locale('ar'));
      await tester.tap(find.text(l10n.permissionOpenSettings));
      await tester.pumpAndSettle();

      expect(logger.warnings, isNotEmpty);
      expect(find.text(l10n.permissionOpenSettings), findsOneWidget);
    });

    testWidgets('the loading skeleton body is localized', (tester) async {
      final remote = _PendingRemote();
      final cubit = _cubitFor(remote);
      final service = _FakeNotificationService(
        NotificationPermissionStatus.granted,
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(
        testHarness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: (_) {},
          ),
          locale: AppLocalizationConfig.english,
        ),
      );
      await tester.pump();

      final l10n = await loadLocalizations(AppLocalizationConfig.english);
      expect(find.text(l10n.notificationsSkeletonBody), findsWidgets);
      expect(
        find.text(
          'وصلتك رسالة جديدة الآن. افتحها لقراءة التفاصيل كاملة والرد '
          'عليها في الوقت المتاح.',
        ),
        findsNothing,
      );
      remote.gate.complete(const <AppNotification>[]);
      await tester.pumpAndSettle();
    });

    testWidgets('the empty state message is capped at the design width', (
      tester,
    ) async {
      final cubit = _cubitFor(_EmptyRemote());
      final service = _FakeNotificationService(
        NotificationPermissionStatus.granted,
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(
        testHarness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = await loadLocalizations(const Locale('ar'));
      expect(
        tester.getSize(find.text(l10n.notificationsEmptyMessage)).width,
        lessThanOrEqualTo(315),
      );
    });

    testWidgets('loading shows the skeleton, the empty state shows none', (
      tester,
    ) async {
      final remote = _PendingRemote();
      final cubit = _cubitFor(remote);
      final service = _FakeNotificationService(
        NotificationPermissionStatus.granted,
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(
        testHarness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: (_) {},
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(AppSkeleton), findsOneWidget);
      final l10n = await loadLocalizations(const Locale('ar'));
      // Counts are unknown while loading, so the chips stay hidden.
      expect(find.text(l10n.notificationsFilterAll), findsNothing);

      remote.gate.complete(const <AppNotification>[]);
      await tester.pumpAndSettle();

      expect(find.byType(AppSkeleton), findsNothing);
      expect(find.text(l10n.notificationsEmptyTitle), findsOneWidget);
      expect(_chipCount(l10n.notificationsFilterAll, '0'), findsOneWidget);
      expect(_chipCount(l10n.notificationsFilterUnread, '0'), findsOneWidget);
      expect(_chipCount(l10n.notificationsFilterRead, '0'), findsOneWidget);
    });

    testWidgets('error shows no skeleton and retry returns to it', (
      tester,
    ) async {
      final remote = _FailThenPendingRemote();
      final cubit = _cubitFor(remote);
      final service = _FakeNotificationService(
        NotificationPermissionStatus.granted,
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(
        testHarness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = await loadLocalizations(const Locale('ar'));
      expect(find.byType(AppSkeleton), findsNothing);
      expect(find.text(l10n.actionRetry), findsOneWidget);

      await tester.tap(find.text(l10n.actionRetry));
      await tester.pump();

      expect(find.byType(AppSkeleton), findsOneWidget);

      remote.gate.complete(const <AppNotification>[]);
      await tester.pumpAndSettle();
    });

    testWidgets('skeleton rows match loaded row heights at 360 and 375', (
      tester,
    ) async {
      double heightOfFirstTile() =>
          tester.getSize(find.byType(NotificationTile).first).height;

      for (final width in <double>[360, 375]) {
        final pending = _PendingRemote();
        final loadingCubit = _cubitFor(pending);
        addTearDown(loadingCubit.close);
        await tester.pumpWidget(
          testHarness(
            NotificationsPage(
              cubit: loadingCubit,
              notificationService: _FakeNotificationService(
                NotificationPermissionStatus.granted,
              ),
              onOpenRoute: (_) {},
            ),
            surfaceSize: Size(width, 800),
            freshApp: true,
          ),
        );
        await tester.pump();
        final skeletonHeight = heightOfFirstTile();
        pending.gate.complete(const <AppNotification>[]);

        final loadedCubit = _cubitFor(
          MockPharmacistNotificationRemoteDataSource(),
        );
        addTearDown(loadedCubit.close);
        await tester.pumpWidget(
          testHarness(
            NotificationsPage(
              cubit: loadedCubit,
              notificationService: _FakeNotificationService(
                NotificationPermissionStatus.granted,
              ),
              onOpenRoute: (_) {},
            ),
            surfaceSize: Size(width, 800),
            freshApp: true,
          ),
        );
        await tester.pumpAndSettle();

        expect(
          skeletonHeight,
          closeTo(heightOfFirstTile(), 2),
          reason: 'row height at width $width',
        );
      }
    });

    testWidgets('groups notifications by local day with day headers', (
      tester,
    ) async {
      final now = DateTime(2026, 12, 16, 10);
      final cubit = _cubitFor(
        _FixedRemote(<AppNotification>[
          AppNotification(
            id: 'today-1',
            title: 'Today one',
            body: 'First today item',
            type: 'order_confirmed',
            createdAt: DateTime(2026, 12, 16, 9),
          ),
          AppNotification(
            id: 'today-2',
            title: 'Today two',
            body: 'Second today item',
            type: 'order_status_changed',
            createdAt: DateTime(2026, 12, 16, 8),
          ),
          AppNotification(
            id: 'yesterday-1',
            title: 'Yesterday one',
            body: 'Yesterday item',
            type: 'promotion',
            createdAt: DateTime(2026, 12, 15, 9),
          ),
          AppNotification(
            id: 'older-1',
            title: 'Older one',
            body: 'Older item',
            type: 'system_alert',
            createdAt: DateTime(2026, 12, 10, 9),
          ),
        ]),
      );
      final service = _FakeNotificationService(
        NotificationPermissionStatus.granted,
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(
        testHarness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: (_) {},
            now: () => now,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = await loadLocalizations(const Locale('ar'));
      final material = MaterialLocalizations.of(
        tester.element(find.byType(NotificationsPage)),
      );
      final olderLabel = material.formatMediumDate(DateTime(2026, 12, 10));

      expect(find.text(l10n.notificationsToday), findsOneWidget);
      expect(find.text(l10n.notificationsYesterday), findsOneWidget);
      expect(find.text(olderLabel), findsOneWidget);

      final todayY = tester.getTopLeft(find.text(l10n.notificationsToday)).dy;
      final yesterdayY = tester
          .getTopLeft(find.text(l10n.notificationsYesterday))
          .dy;
      final olderY = tester.getTopLeft(find.text(olderLabel)).dy;
      expect(todayY, lessThan(yesterdayY));
      expect(yesterdayY, lessThan(olderY));
    });

    testWidgets('shows relative times and highlights unread rows', (
      tester,
    ) async {
      final now = DateTime(2026, 12, 16, 10);
      NotificationTile tileFor(String title) => tester.widget<NotificationTile>(
        find.ancestor(
          of: find.text(title),
          matching: find.byType(NotificationTile),
        ),
      );
      Material tileSurfaceFor(String title) => tester.widget<Material>(
        find
            .descendant(
              of: find.ancestor(
                of: find.text(title),
                matching: find.byType(NotificationTile),
              ),
              matching: find.byType(Material),
            )
            .first,
      );

      final cubit = _cubitFor(
        _FixedRemote(<AppNotification>[
          AppNotification(
            id: 'just-now',
            title: 'Just now item',
            body: 'Arrived moments ago',
            type: 'order_confirmed',
            createdAt: now.subtract(const Duration(seconds: 30)),
          ),
          AppNotification(
            id: 'minutes',
            title: 'Minutes item',
            body: 'Arrived minutes ago',
            type: 'order_status_changed',
            createdAt: now.subtract(const Duration(minutes: 8)),
          ),
          AppNotification(
            id: 'hours',
            title: 'Hours item',
            body: 'Arrived hours ago',
            type: 'promotion',
            createdAt: now.subtract(const Duration(hours: 2)),
            isRead: true,
          ),
          AppNotification(
            id: 'days',
            title: 'Days item',
            body: 'Arrived days ago',
            type: 'system_alert',
            createdAt: now.subtract(const Duration(days: 3)),
            isRead: true,
          ),
        ]),
      );
      final service = _FakeNotificationService(
        NotificationPermissionStatus.granted,
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(
        testHarness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: (_) {},
            now: () => now,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = await loadLocalizations(const Locale('ar'));
      expect(find.text(l10n.notificationsJustNow), findsOneWidget);
      expect(find.text(l10n.notificationsMinutesAgo(8)), findsOneWidget);
      expect(find.text(l10n.notificationsHoursAgo(2)), findsOneWidget);
      expect(find.text(l10n.notificationsDaysAgo(3)), findsOneWidget);

      expect(find.byType(NotificationUnreadDot), findsNWidgets(2));
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is NotificationUnreadDot &&
              widget.semanticLabel == l10n.notificationsUnreadMarker,
        ),
        findsNWidgets(2),
      );
      expect(tileFor('Just now item').isUnread, isTrue);
      expect(tileFor('Hours item').isUnread, isFalse);
      expect(tileSurfaceFor('Just now item').color, AppColors.surfaceAccent);
      expect(tileSurfaceFor('Hours item').color, AppColors.surfaceWhite);
    });

    testWidgets('shows the empty state illustration', (tester) async {
      final cubit = _cubitFor(_EmptyRemote());
      final service = _FakeNotificationService(
        NotificationPermissionStatus.granted,
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(
        testHarness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = await loadLocalizations(const Locale('ar'));
      expect(find.byKey(notificationsEmptyIllustrationKey), findsOneWidget);
      expect(find.text(l10n.notificationsEmptyTitle), findsOneWidget);
      expect(find.text(l10n.notificationsEmptyMessage), findsOneWidget);
    });

    group('filter chips', () {
      testWidgets(
        'filter by unread, read and all while counts stay inbox totals',
        (tester) async {
          final now = DateTime(2026, 12, 16, 10);
          final cubit = _cubitFor(_FixedRemote(_mixedReadItems(now)));
          final service = _FakeNotificationService(
            NotificationPermissionStatus.granted,
          );
          addTearDown(cubit.close);

          await tester.pumpWidget(
            testHarness(
              NotificationsPage(
                cubit: cubit,
                notificationService: service,
                onOpenRoute: (_) {},
                now: () => now,
              ),
            ),
          );
          await tester.pumpAndSettle();

          final l10n = await loadLocalizations(const Locale('ar'));
          final all = l10n.notificationsFilterAll;
          final unread = l10n.notificationsFilterUnread;
          final read = l10n.notificationsFilterRead;

          expect(find.byType(NotificationTile), findsNWidgets(4));
          expect(find.text(l10n.notificationsToday), findsOneWidget);
          expect(find.text(l10n.notificationsYesterday), findsOneWidget);
          expect(_chipCount(all, '4'), findsOneWidget);
          expect(_chipCount(unread, '2'), findsOneWidget);
          expect(_chipCount(read, '2'), findsOneWidget);

          await tester.tap(find.text(unread));
          await tester.pumpAndSettle();

          expect(find.text('Unread today'), findsOneWidget);
          expect(find.text('Unread yesterday'), findsOneWidget);
          expect(find.text('Read today'), findsNothing);
          expect(find.text('Read yesterday'), findsNothing);
          expect(find.text(l10n.notificationsToday), findsOneWidget);
          expect(find.text(l10n.notificationsYesterday), findsOneWidget);
          // Totals still describe the whole inbox, not the filtered list.
          expect(_chipCount(all, '4'), findsOneWidget);
          expect(_chipCount(unread, '2'), findsOneWidget);
          expect(_chipCount(read, '2'), findsOneWidget);
          expect(_textColor(tester, unread), AppColors.textOnDark);
          expect(_textColor(tester, all), AppColors.textAccent);
          expect(_chipCountColor(tester, unread, '2'), AppColors.textOnDark);

          await tester.tap(find.text(read));
          await tester.pumpAndSettle();

          expect(find.text('Read today'), findsOneWidget);
          expect(find.text('Read yesterday'), findsOneWidget);
          expect(find.text('Unread today'), findsNothing);
          expect(find.text('Unread yesterday'), findsNothing);
          expect(find.text(l10n.notificationsToday), findsOneWidget);
          expect(find.text(l10n.notificationsYesterday), findsOneWidget);
          expect(_chipCount(all, '4'), findsOneWidget);
          expect(_chipCount(unread, '2'), findsOneWidget);
          expect(_chipCount(read, '2'), findsOneWidget);
          expect(_textColor(tester, read), AppColors.textOnDark);
          expect(_textColor(tester, unread), AppColors.textAccent);

          await tester.tap(find.text(all));
          await tester.pumpAndSettle();

          expect(find.byType(NotificationTile), findsNWidgets(4));
          expect(_textColor(tester, all), AppColors.textOnDark);
          expect(_textColor(tester, read), AppColors.textAccent);
        },
      );

      testWidgets(
        'reading the last unread item in the unread filter empties it',
        (tester) async {
          final now = DateTime(2026, 12, 16, 10);
          final cubit = _cubitFor(
            _FixedRemote(<AppNotification>[
              AppNotification(
                id: 'unread-today',
                title: 'Unread today',
                body: 'Unread item from today.',
                type: 'system_alert',
                createdAt: now.subtract(const Duration(minutes: 30)),
              ),
              AppNotification(
                id: 'read-today',
                title: 'Read today',
                body: 'Read item from today.',
                type: 'system_alert',
                createdAt: now.subtract(const Duration(hours: 2)),
                isRead: true,
              ),
            ]),
          );
          final service = _FakeNotificationService(
            NotificationPermissionStatus.granted,
          );
          addTearDown(cubit.close);

          await tester.pumpWidget(
            testHarness(
              NotificationsPage(
                cubit: cubit,
                notificationService: service,
                onOpenRoute: (_) {},
                now: () => now,
              ),
            ),
          );
          await tester.pumpAndSettle();

          final l10n = await loadLocalizations(const Locale('ar'));
          final unread = l10n.notificationsFilterUnread;

          await tester.tap(find.text(unread));
          await tester.pumpAndSettle();

          expect(find.byType(NotificationTile), findsOneWidget);
          expect(find.text('Unread today'), findsOneWidget);
          expect(_chipCount(l10n.notificationsFilterAll, '2'), findsOneWidget);
          expect(_chipCount(unread, '1'), findsOneWidget);
          expect(_chipCount(l10n.notificationsFilterRead, '1'), findsOneWidget);

          await tester.tap(find.text('Unread today'));
          await tester.pumpAndSettle();

          expect(find.byType(NotificationTile), findsNothing);
          expect(find.byKey(notificationsEmptyIllustrationKey), findsOneWidget);
          expect(find.text(l10n.notificationsEmptyUnreadTitle), findsOneWidget);
          expect(
            find.text(l10n.notificationsEmptyUnreadMessage),
            findsOneWidget,
          );
          // The Unread chip stays selected on its new zero count.
          expect(_textColor(tester, unread), AppColors.textOnDark);
          expect(_chipCountColor(tester, unread, '0'), AppColors.textOnDark);
          expect(_chipCount(l10n.notificationsFilterAll, '2'), findsOneWidget);
          expect(_chipCount(unread, '0'), findsOneWidget);
          expect(_chipCount(l10n.notificationsFilterRead, '2'), findsOneWidget);

          await tester.tap(find.text(l10n.notificationsFilterRead));
          await tester.pumpAndSettle();

          expect(find.byType(NotificationTile), findsNWidgets(2));
          expect(find.text('Unread today'), findsOneWidget);
          expect(find.text('Read today'), findsOneWidget);
        },
      );

      testWidgets('shows the unread empty state when every item is read', (
        tester,
      ) async {
        final now = DateTime(2026, 12, 16, 10);
        final cubit = _cubitFor(
          _FixedRemote(<AppNotification>[
            AppNotification(
              id: 'read-1',
              title: 'Read one',
              body: 'First read item.',
              type: 'system_alert',
              createdAt: now.subtract(const Duration(hours: 1)),
              isRead: true,
            ),
            AppNotification(
              id: 'read-2',
              title: 'Read two',
              body: 'Second read item.',
              type: 'system_alert',
              createdAt: now.subtract(const Duration(hours: 3)),
              isRead: true,
            ),
          ]),
        );
        final service = _FakeNotificationService(
          NotificationPermissionStatus.granted,
        );
        addTearDown(cubit.close);

        await tester.pumpWidget(
          testHarness(
            NotificationsPage(
              cubit: cubit,
              notificationService: service,
              onOpenRoute: (_) {},
              now: () => now,
            ),
          ),
        );
        await tester.pumpAndSettle();

        final l10n = await loadLocalizations(const Locale('ar'));
        expect(_chipCount(l10n.notificationsFilterAll, '2'), findsOneWidget);
        expect(_chipCount(l10n.notificationsFilterUnread, '0'), findsOneWidget);
        expect(_chipCount(l10n.notificationsFilterRead, '2'), findsOneWidget);

        await tester.tap(find.text(l10n.notificationsFilterUnread));
        await tester.pumpAndSettle();

        expect(find.byType(NotificationTile), findsNothing);
        expect(find.byKey(notificationsEmptyIllustrationKey), findsOneWidget);
        expect(find.text(l10n.notificationsEmptyUnreadTitle), findsOneWidget);
        expect(find.text(l10n.notificationsEmptyUnreadMessage), findsOneWidget);
        expect(
          _textColor(tester, l10n.notificationsFilterUnread),
          AppColors.textOnDark,
        );
        expect(
          _chipCountColor(tester, l10n.notificationsFilterUnread, '0'),
          AppColors.textOnDark,
        );

        await tester.tap(find.text(l10n.notificationsFilterRead));
        await tester.pumpAndSettle();

        expect(find.byType(NotificationTile), findsNWidgets(2));
        expect(find.text(l10n.notificationsEmptyUnreadTitle), findsNothing);
        expect(
          _textColor(tester, l10n.notificationsFilterRead),
          AppColors.textOnDark,
        );
      });

      testWidgets('empty inbox chips show approved Arabic copy per filter', (
        tester,
      ) async {
        final cubit = _cubitFor(_EmptyRemote());
        final service = _FakeNotificationService(
          NotificationPermissionStatus.granted,
        );
        addTearDown(cubit.close);

        await tester.pumpWidget(
          testHarness(
            NotificationsPage(
              cubit: cubit,
              notificationService: service,
              onOpenRoute: (_) {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('الكل'), findsOneWidget);
        expect(find.text('غير المقروء'), findsOneWidget);
        expect(find.text('المقروء'), findsOneWidget);
        expect(find.text('0'), findsNWidgets(3));
        expect(find.text('لا توجد إشعارات بعد'), findsOneWidget);
        expect(
          find.text('أول ما يوصلك تحديث عن طلباتك أو حسابك، هتلاقيه هنا.'),
          findsOneWidget,
        );
        expect(_textColor(tester, 'الكل'), AppColors.textOnDark);

        await tester.tap(find.text('غير المقروء'));
        await tester.pumpAndSettle();

        expect(find.text('لا توجد إشعارات غير مقروءة'), findsOneWidget);
        expect(
          find.text('قرأت كل الإشعارات. أي تحديث جديد هيظهر هنا.'),
          findsOneWidget,
        );
        expect(find.text('لا توجد إشعارات بعد'), findsNothing);
        expect(find.byKey(notificationsEmptyIllustrationKey), findsOneWidget);
        expect(_textColor(tester, 'غير المقروء'), AppColors.textOnDark);
        expect(_textColor(tester, 'الكل'), AppColors.textAccent);

        await tester.tap(find.text('المقروء'));
        await tester.pumpAndSettle();

        expect(find.text('لا توجد إشعارات مقروءة'), findsOneWidget);
        expect(find.text('الإشعارات اللي تفتحها هتظهر هنا.'), findsOneWidget);
        expect(find.text('لا توجد إشعارات غير مقروءة'), findsNothing);
        expect(_textColor(tester, 'المقروء'), AppColors.textOnDark);
        expect(_textColor(tester, 'غير المقروء'), AppColors.textAccent);
        expect(find.text('0'), findsNWidgets(3));

        await tester.tap(find.text('الكل'));
        await tester.pumpAndSettle();

        expect(find.text('لا توجد إشعارات بعد'), findsOneWidget);
        expect(find.byKey(notificationsEmptyIllustrationKey), findsOneWidget);
        expect(_textColor(tester, 'الكل'), AppColors.textOnDark);
      });

      testWidgets('empty inbox chips show approved English copy per filter', (
        tester,
      ) async {
        final cubit = _cubitFor(_EmptyRemote());
        final service = _FakeNotificationService(
          NotificationPermissionStatus.granted,
        );
        addTearDown(cubit.close);

        await tester.pumpWidget(
          testHarness(
            NotificationsPage(
              cubit: cubit,
              notificationService: service,
              onOpenRoute: (_) {},
            ),
            locale: AppLocalizationConfig.english,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('All'), findsOneWidget);
        expect(find.text('Unread'), findsOneWidget);
        expect(find.text('Read'), findsOneWidget);
        expect(find.text('0'), findsNWidgets(3));
        expect(find.text('No notifications yet'), findsOneWidget);
        expect(
          find.text('Updates about your orders or account will appear here.'),
          findsOneWidget,
        );
        expect(_textColor(tester, 'All'), AppColors.textOnDark);

        await tester.tap(find.text('Unread'));
        await tester.pumpAndSettle();

        expect(find.text('No unread notifications'), findsOneWidget);
        expect(
          find.text("You're all caught up. New updates will appear here."),
          findsOneWidget,
        );
        expect(find.text('No notifications yet'), findsNothing);
        expect(find.byKey(notificationsEmptyIllustrationKey), findsOneWidget);
        expect(_textColor(tester, 'Unread'), AppColors.textOnDark);
        expect(_textColor(tester, 'All'), AppColors.textAccent);

        await tester.tap(find.text('Read'));
        await tester.pumpAndSettle();

        expect(find.text('No read notifications'), findsOneWidget);
        expect(
          find.text('Notifications you open will appear here.'),
          findsOneWidget,
        );
        expect(find.text('No unread notifications'), findsNothing);
        expect(_textColor(tester, 'Read'), AppColors.textOnDark);
        expect(_textColor(tester, 'Unread'), AppColors.textAccent);

        await tester.tap(find.text('All'));
        await tester.pumpAndSettle();

        expect(find.text('No notifications yet'), findsOneWidget);
      });

      testWidgets('chips keep a full 48dp tap target and approved tokens', (
        tester,
      ) async {
        final cubit = _cubitFor(MockPharmacistNotificationRemoteDataSource());
        final service = _FakeNotificationService(
          NotificationPermissionStatus.granted,
        );
        addTearDown(cubit.close);

        await tester.pumpWidget(
          testHarness(
            NotificationsPage(
              cubit: cubit,
              notificationService: service,
              onOpenRoute: (_) {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        final l10n = await loadLocalizations(const Locale('ar'));
        final all = l10n.notificationsFilterAll;
        final unread = l10n.notificationsFilterUnread;
        final read = l10n.notificationsFilterRead;

        for (final label in <String>[all, unread, read]) {
          final size = tester.getSize(_chip(label));
          expect(size.height, greaterThanOrEqualTo(48), reason: label);
          expect(size.width, greaterThanOrEqualTo(48), reason: label);
        }

        final selectedLayers = _chipLayers(tester, all);
        expect(selectedLayers, hasLength(2));
        final selectedPill = selectedLayers.first;
        final selectedCapsule = selectedLayers.last;
        final selectedPillDecoration =
            selectedPill.decoration! as BoxDecoration;
        expect(selectedPillDecoration.color, AppColors.actionPrimary);
        expect(selectedPillDecoration.borderRadius, AppRadius.pill);
        expect(
          (selectedPillDecoration.border! as Border).top.color,
          AppColors.actionPrimary,
        );
        expect(selectedPill.constraints, const BoxConstraints(minHeight: 36));
        expect(
          selectedPill.padding,
          const EdgeInsetsDirectional.fromSTEB(12, 6, 6, 6),
        );
        final selectedCapsuleDecoration =
            selectedCapsule.decoration! as BoxDecoration;
        expect(selectedCapsuleDecoration.color, const Color(0x380F2B29));
        expect(selectedCapsuleDecoration.borderRadius, AppRadius.pill);
        expect(
          (selectedCapsuleDecoration.border! as Border).top.color,
          const Color(0x1AFFFFFF),
        );
        expect(
          selectedCapsule.constraints,
          const BoxConstraints(minWidth: 24, minHeight: 24),
        );
        expect(
          selectedCapsule.padding,
          const EdgeInsets.symmetric(horizontal: 6),
        );

        final unselectedLayers = _chipLayers(tester, unread);
        expect(unselectedLayers, hasLength(2));
        final unselectedPillDecoration =
            unselectedLayers.first.decoration! as BoxDecoration;
        expect(unselectedPillDecoration.color, AppColors.surfaceWhite);
        expect(
          (unselectedPillDecoration.border! as Border).top.color,
          AppColors.borderDefault,
        );
        final unselectedCapsuleDecoration =
            unselectedLayers.last.decoration! as BoxDecoration;
        expect(unselectedCapsuleDecoration.color, AppColors.surfaceAccent);
        expect(
          (unselectedCapsuleDecoration.border! as Border).top.color,
          AppColors.primary200,
        );

        final labelStyle = tester.widget<Text>(find.text(all)).style!;
        expect(labelStyle.fontSize, 13);
        expect(labelStyle.fontWeight, FontWeight.w600);
        final countStyle = tester.widget<Text>(_chipCount(all, '6')).style!;
        expect(countStyle.fontSize, 12);
        expect(countStyle.fontWeight, FontWeight.w600);
      });

      testWidgets('chips expose grouped semantics with counts and selection', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        final cubit = _cubitFor(MockPharmacistNotificationRemoteDataSource());
        final service = _FakeNotificationService(
          NotificationPermissionStatus.granted,
        );
        addTearDown(cubit.close);

        await tester.pumpWidget(
          testHarness(
            NotificationsPage(
              cubit: cubit,
              notificationService: service,
              onOpenRoute: (_) {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        final l10n = await loadLocalizations(const Locale('ar'));
        final all = l10n.notificationsFilterAll;
        final unread = l10n.notificationsFilterUnread;
        final read = l10n.notificationsFilterRead;

        expect(
          find.bySemanticsLabel(l10n.notificationsFilterLabel),
          findsOneWidget,
        );
        expect(find.bySemanticsLabel('$all 6'), findsOneWidget);
        expect(find.bySemanticsLabel('$unread 3'), findsOneWidget);
        expect(find.bySemanticsLabel('$read 3'), findsOneWidget);

        final allNode = tester.getSemantics(find.bySemanticsLabel('$all 6'));
        expect(allNode.flagsCollection.isButton, isTrue);
        expect(allNode.flagsCollection.isSelected, Tristate.isTrue);
        expect(
          allNode.getSemanticsData().hasAction(SemanticsAction.tap),
          isTrue,
        );
        final unreadNode = tester.getSemantics(
          find.bySemanticsLabel('$unread 3'),
        );
        expect(unreadNode.flagsCollection.isButton, isTrue);
        expect(unreadNode.flagsCollection.isSelected, Tristate.isFalse);

        await tester.tap(find.text(unread));
        await tester.pumpAndSettle();

        expect(
          tester
              .getSemantics(find.bySemanticsLabel('$unread 3'))
              .flagsCollection
              .isSelected,
          Tristate.isTrue,
        );
        expect(
          tester
              .getSemantics(find.bySemanticsLabel('$all 6'))
              .flagsCollection
              .isSelected,
          Tristate.isFalse,
        );

        await tester.tap(find.text(all));
        await tester.pumpAndSettle();
        await tester.tap(find.text('طلب روشتة جديد'));
        await tester.pumpAndSettle();

        expect(find.bySemanticsLabel('$all 6'), findsOneWidget);
        expect(find.bySemanticsLabel('$unread 2'), findsOneWidget);
        expect(find.bySemanticsLabel('$read 4'), findsOneWidget);
        expect(find.bySemanticsLabel('$unread 3'), findsNothing);

        semantics.dispose();
      });
    });

    testWidgets('walks loaded, empty and loading states at 320 to tablet', (
      tester,
    ) async {
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      const sizes = <(String, Size)>[
        ('320', Size(320, 640)),
        ('360', Size(360, 780)),
        ('375', Size(375, 812)),
        ('tablet', Size(768, 1024)),
      ];
      const locales = <Locale>[
        AppLocalizationConfig.arabic,
        AppLocalizationConfig.english,
      ];

      for (final locale in locales) {
        final l10n = await loadLocalizations(locale);
        for (final (sizeName, size) in sizes) {
          final label = 'notifications ${locale.languageCode} $sizeName';
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = size;

          final loadedCubit = _cubitFor(
            MockPharmacistNotificationRemoteDataSource(),
          );
          addTearDown(loadedCubit.close);
          await tester.pumpWidget(
            testHarness(
              NotificationsPage(
                key: UniqueKey(),
                cubit: loadedCubit,
                notificationService: _FakeNotificationService(
                  NotificationPermissionStatus.granted,
                ),
                onOpenRoute: (_) {},
                now: () => MockPharmacistNotificationRemoteDataSource.seededNow,
              ),
              locale: locale,
              textScaleFactor: 1.3,
              freshApp: true,
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$label loaded');
          expect(find.byType(NotificationTile), findsWidgets, reason: label);
          expect(find.text(l10n.notificationsToday), findsOneWidget);
          expect(
            _chipCount(l10n.notificationsFilterAll, '6'),
            findsOneWidget,
            reason: label,
          );
          expect(
            _chipCount(l10n.notificationsFilterUnread, '3'),
            findsOneWidget,
            reason: label,
          );
          expect(
            _chipCount(l10n.notificationsFilterRead, '3'),
            findsOneWidget,
            reason: label,
          );

          final emptyCubit = _cubitFor(_EmptyRemote());
          addTearDown(emptyCubit.close);
          await tester.pumpWidget(
            testHarness(
              NotificationsPage(
                key: UniqueKey(),
                cubit: emptyCubit,
                notificationService: _FakeNotificationService(
                  NotificationPermissionStatus.granted,
                ),
                onOpenRoute: (_) {},
              ),
              locale: locale,
              textScaleFactor: 1.3,
              freshApp: true,
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$label empty');
          expect(find.text(l10n.notificationsEmptyTitle), findsOneWidget);
          expect(find.byKey(notificationsEmptyIllustrationKey), findsOneWidget);
          expect(
            _chipCount(l10n.notificationsFilterAll, '0'),
            findsOneWidget,
            reason: label,
          );
          expect(
            _chipCount(l10n.notificationsFilterUnread, '0'),
            findsOneWidget,
            reason: label,
          );
          expect(
            _chipCount(l10n.notificationsFilterRead, '0'),
            findsOneWidget,
            reason: label,
          );

          final pending = _PendingRemote();
          final loadingCubit = _cubitFor(pending);
          addTearDown(loadingCubit.close);
          await tester.pumpWidget(
            testHarness(
              NotificationsPage(
                key: UniqueKey(),
                cubit: loadingCubit,
                notificationService: _FakeNotificationService(
                  NotificationPermissionStatus.granted,
                ),
                onOpenRoute: (_) {},
              ),
              locale: locale,
              textScaleFactor: 1.3,
              freshApp: true,
            ),
          );
          await tester.pump();
          expect(tester.takeException(), isNull, reason: '$label loading');
          expect(find.byType(AppSkeleton), findsOneWidget);
          expect(
            find.text(l10n.notificationsFilterAll),
            findsNothing,
            reason: '$label loading chips',
          );
          pending.gate.complete(const <AppNotification>[]);
          await tester.pumpAndSettle();
        }
      }
    });
  });
}

final class _FixedRemote implements NotificationRemoteDataSource {
  _FixedRemote(this.items);

  final List<AppNotification> items;

  @override
  Future<List<AppNotification>> fetchNotifications() async => items;
}

final class _UnknownRemote implements NotificationRemoteDataSource {
  @override
  Future<List<AppNotification>> fetchNotifications() async => <AppNotification>[
    AppNotification(
      id: 'unknown-001',
      title: 'رسالة غامضة',
      body: 'نوع لم يعرفه التطبيق بعد.',
      type: 'future_type',
      relatedId: 'req-001',
      createdAt: DateTime.utc(2026, 12, 14, 9),
    ),
  ];
}
