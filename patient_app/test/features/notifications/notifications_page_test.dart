import 'dart:async';

import 'package:flutter_notification_kit/flutter_notification_kit.dart';
import 'package:flutter_notification_kit/src/data/notification_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patient_app/app/di/service_locator.dart';
import 'package:patient_app/core/localization/app_localization_config.dart';
import 'package:patient_app/core/logging/app_logger.dart';
import 'package:patient_app/core/presentation/widgets/widgets.dart';
import 'package:patient_app/core/theme/app_theme.dart';
import 'package:patient_app/core/theme/tokens/tokens.dart';
import 'package:patient_app/features/notifications/data/mock_notification_remote_data_source.dart';
import 'package:patient_app/features/notifications/presentation/pages/notifications_page.dart';
import 'package:patient_app/features/notifications/presentation/widgets/notification_tile.dart';
import 'package:patient_app/l10n/generated/app_localizations.dart';

Widget _harness(
  Widget child, {
  Locale locale = AppLocalizationConfig.arabic,
  double textScaleFactor = 1,
}) => MaterialApp(
  locale: locale,
  theme: AppTheme.light,
  localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
    AppLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ],
  supportedLocales: AppLocalizationConfig.supportedLocales,
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(textScaleFactor)),
      child: child,
    ),
  ),
);

Future<AppLocalizations> _l10n({
  Locale locale = AppLocalizationConfig.arabic,
}) => AppLocalizations.delegate.load(locale);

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
        type: 'patient_system_alert',
        createdAt: DateTime.utc(2026, 12, 14, 9),
      ),
  ];
}

final class _EmptyRemote implements NotificationRemoteDataSource {
  @override
  Future<List<AppNotification>> fetchNotifications() async =>
      const <AppNotification>[];
}

final class _UnknownRemote implements NotificationRemoteDataSource {
  @override
  Future<List<AppNotification>> fetchNotifications() async => <AppNotification>[
    AppNotification(
      id: 'unknown-001',
      title: 'رسالة غامضة',
      body: 'نوع لم يعرفه التطبيق بعد.',
      type: 'future_type',
      relatedId: 'order-101',
      createdAt: DateTime.utc(2026, 12, 14, 9),
    ),
  ];
}

final class _FakeNotificationService implements LocalNotificationService {
  _FakeNotificationService(this.status);

  NotificationPermissionStatus status;
  int requestCalls = 0;
  int settingsCalls = 0;
  NotificationPermissionStatus requestResult =
      NotificationPermissionStatus.granted;
  bool permissionStatusThrows = false;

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
    status = requestResult;
    return status;
  }

  @override
  Future<bool> openNotificationSettings() async {
    settingsCalls++;
    return true;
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

void main() {
  group('NotificationsPage', () {
    testWidgets('shows the seeded list with the unread badge', (tester) async {
      final cubit = _cubitFor(MockPatientNotificationRemoteDataSource());
      final service = _FakeNotificationService(
        NotificationPermissionStatus.granted,
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(
        _harness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = await _l10n();
      expect(find.byType(NotificationTile), findsWidgets);
      expect(find.text(l10n.notificationsTitle), findsWidgets);
      // Two seeded unread items, drawn as the badge count.
      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('tapping a notification marks it read and opens its route', (
      tester,
    ) async {
      final cubit = _cubitFor(MockPatientNotificationRemoteDataSource());
      final service = _FakeNotificationService(
        NotificationPermissionStatus.granted,
      );
      final opened = <String>[];
      addTearDown(cubit.close);

      await tester.pumpWidget(
        _harness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: opened.add,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('رد الصيدلية على طلبك'));
      await tester.pumpAndSettle();

      expect(opened, <String>['/']);
      expect(find.text('1'), findsOneWidget);
    });

    testWidgets('an unknown type never navigates', (tester) async {
      final cubit = _cubitFor(_UnknownRemote());
      final service = _FakeNotificationService(
        NotificationPermissionStatus.granted,
      );
      final opened = <String>[];
      addTearDown(cubit.close);

      await tester.pumpWidget(
        _harness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: opened.add,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('رسالة غامضة'));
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
        _harness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = await _l10n();
      expect(find.text(l10n.notificationsEmptyTitle), findsOneWidget);
    });

    testWidgets('shows the error state with a retry that reloads', (
      tester,
    ) async {
      final cubit = _cubitFor(
        MockPatientNotificationRemoteDataSource(simulateFailure: true),
      );
      final service = _FakeNotificationService(
        NotificationPermissionStatus.granted,
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(
        _harness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = await _l10n();
      expect(find.text(l10n.actionRetry), findsOneWidget);

      await tester.tap(find.text(l10n.actionRetry));
      await tester.pumpAndSettle();

      // Still failing, so the retry is offered again rather than a list.
      expect(find.text(l10n.actionRetry), findsOneWidget);
      expect(find.byType(NotificationTile), findsNothing);
    });

    testWidgets('permission banner is neutral and requests on tap', (
      tester,
    ) async {
      final cubit = _cubitFor(MockPatientNotificationRemoteDataSource());
      final service = _FakeNotificationService(
        NotificationPermissionStatus.denied,
      )..requestResult = NotificationPermissionStatus.granted;
      addTearDown(cubit.close);

      await tester.pumpWidget(
        _harness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = await _l10n();
      expect(find.text(l10n.notificationsPermissionMessage), findsOneWidget);
      expect(service.requestCalls, 0);

      await tester.tap(find.text(l10n.notificationsPermissionAction));
      await tester.pumpAndSettle();

      expect(service.requestCalls, 1);
      expect(find.text(l10n.notificationsPermissionMessage), findsNothing);
    });

    testWidgets('a permanently denied result opens settings on the next tap', (
      tester,
    ) async {
      final cubit = _cubitFor(MockPatientNotificationRemoteDataSource());
      final service = _FakeNotificationService(
        NotificationPermissionStatus.denied,
      )..requestResult = NotificationPermissionStatus.permanentlyDenied;
      addTearDown(cubit.close);

      await tester.pumpWidget(
        _harness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = await _l10n();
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
            type: 'patient_system_alert',
            createdAt: DateTime.utc(2026, 12, 14, 8),
          ),
        ];
      final cubit = _cubitFor(
        MockPatientNotificationRemoteDataSource(simulateFailure: true),
        local: local,
      );
      final service = _FakeNotificationService(
        NotificationPermissionStatus.granted,
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(
        _harness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = await _l10n();
      expect(find.text(l10n.notificationsStaleMessage), findsOneWidget);
      expect(find.text('رسالة محفوظة'), findsOneWidget);
    });

    testWidgets('a fresh list shows no stale indicator', (tester) async {
      final cubit = _cubitFor(MockPatientNotificationRemoteDataSource());
      final service = _FakeNotificationService(
        NotificationPermissionStatus.granted,
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(
        _harness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = await _l10n();
      expect(find.text(l10n.notificationsStaleMessage), findsNothing);
      expect(find.byType(NotificationTile), findsWidgets);
    });

    testWidgets('a failing permission check is logged and stays hidden', (
      tester,
    ) async {
      final logger = _FakeAppLogger();
      serviceLocator.registerSingleton<AppLogger>(logger);
      addTearDown(() => serviceLocator.unregister<AppLogger>());

      final cubit = _cubitFor(MockPatientNotificationRemoteDataSource());
      final service = _FakeNotificationService(
        NotificationPermissionStatus.granted,
      )..permissionStatusThrows = true;
      addTearDown(cubit.close);

      await tester.pumpWidget(
        _harness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = await _l10n();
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
        MockPatientNotificationRemoteDataSource(),
        local: local,
      );
      final service = _FakeNotificationService(
        NotificationPermissionStatus.granted,
      );
      final opened = <String>[];
      addTearDown(cubit.close);

      await tester.pumpWidget(
        _harness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: opened.add,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('رد الصيدلية على طلبك'));
      await tester.pump();

      // The route opened while the write was still pending.
      expect(local.markStarted, isTrue);
      expect(opened, <String>['/']);

      local.markGate.completeError(StateError('cache write failed'));
      await tester.pumpAndSettle();

      // The failure surfaces on the inbox instead of being swallowed.
      expect(
        find.text('Could not mark the notification as read.'),
        findsOneWidget,
      );
      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('the unread badge caps at 99+ above ninety nine', (
      tester,
    ) async {
      final cubit = _cubitFor(_BulkRemote(100));
      final service = _FakeNotificationService(
        NotificationPermissionStatus.granted,
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(
        _harness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('99+'), findsOneWidget);
    });

    testWidgets('the unread badge shows the exact count at ninety nine', (
      tester,
    ) async {
      final cubit = _cubitFor(_BulkRemote(99));
      final service = _FakeNotificationService(
        NotificationPermissionStatus.granted,
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(
        _harness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('99'), findsOneWidget);
      expect(find.text('99+'), findsNothing);
    });

    testWidgets('a mark as read failure shows its banner', (tester) async {
      final cubit = _cubitFor(
        MockPatientNotificationRemoteDataSource(),
        local: _FailingMarkLocalDataSource(),
      );
      final service = _FakeNotificationService(
        NotificationPermissionStatus.granted,
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(
        _harness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('رد الصيدلية على طلبك'));
      await tester.pumpAndSettle();

      expect(
        find.text('Could not mark the notification as read.'),
        findsOneWidget,
      );
      // Still unread: the badge count did not move.
      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('a passive permanent denial offers settings only', (
      tester,
    ) async {
      final cubit = _cubitFor(MockPatientNotificationRemoteDataSource());
      final service = _FakeNotificationService(
        NotificationPermissionStatus.permanentlyDenied,
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(
        _harness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = await _l10n();
      expect(find.text(l10n.permissionOpenSettings), findsOneWidget);
      expect(service.requestCalls, 0);

      await tester.tap(find.text(l10n.permissionOpenSettings));
      await tester.pumpAndSettle();

      expect(service.settingsCalls, 1);
      expect(service.requestCalls, 0);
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
            type: 'pharmacy_reply',
            createdAt: DateTime(2026, 12, 16, 9),
          ),
          AppNotification(
            id: 'today-2',
            title: 'Today two',
            body: 'Second today item',
            type: 'patient_order_status_changed',
            createdAt: DateTime(2026, 12, 16, 8),
          ),
          AppNotification(
            id: 'yesterday-1',
            title: 'Yesterday one',
            body: 'Yesterday item',
            type: 'pharmacy_reply',
            createdAt: DateTime(2026, 12, 15, 9),
          ),
          AppNotification(
            id: 'older-1',
            title: 'Older one',
            body: 'Older item',
            type: 'patient_system_alert',
            createdAt: DateTime(2026, 12, 10, 9),
          ),
        ]),
      );
      final service = _FakeNotificationService(
        NotificationPermissionStatus.granted,
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(
        _harness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: (_) {},
            now: () => now,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = await _l10n();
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
            type: 'pharmacy_reply',
            createdAt: now.subtract(const Duration(seconds: 30)),
          ),
          AppNotification(
            id: 'minutes',
            title: 'Minutes item',
            body: 'Arrived minutes ago',
            type: 'patient_order_status_changed',
            createdAt: now.subtract(const Duration(minutes: 8)),
          ),
          AppNotification(
            id: 'hours',
            title: 'Hours item',
            body: 'Arrived hours ago',
            type: 'pharmacy_reply',
            createdAt: now.subtract(const Duration(hours: 2)),
            isRead: true,
          ),
          AppNotification(
            id: 'days',
            title: 'Days item',
            body: 'Arrived days ago',
            type: 'patient_system_alert',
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
        _harness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: (_) {},
            now: () => now,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = await _l10n();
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
        _harness(
          NotificationsPage(
            cubit: cubit,
            notificationService: service,
            onOpenRoute: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = await _l10n();
      expect(find.byKey(notificationsEmptyIllustrationKey), findsOneWidget);
      expect(find.text(l10n.notificationsEmptyTitle), findsOneWidget);
      expect(find.text(l10n.notificationsEmptyMessage), findsOneWidget);
    });

    testWidgets('loading shows the skeleton, then rows match its geometry', (
      tester,
    ) async {
      addTearDown(() => tester.binding.setSurfaceSize(null));

      for (final width in <double>[360, 375]) {
        await tester.binding.setSurfaceSize(Size(width, 800));
        final pending = _PendingRemote();
        final loadingCubit = _cubitFor(pending);
        addTearDown(loadingCubit.close);
        await tester.pumpWidget(
          _harness(
            NotificationsPage(
              key: UniqueKey(),
              cubit: loadingCubit,
              notificationService: _FakeNotificationService(
                NotificationPermissionStatus.granted,
              ),
              onOpenRoute: (_) {},
            ),
          ),
        );
        await tester.pump();
        expect(find.byType(AppSkeleton), findsOneWidget);
        final skeletonHeight = tester
            .getSize(find.byType(NotificationTile).first)
            .height;
        pending.gate.complete(const <AppNotification>[]);
        await tester.pump();

        final loadedCubit = _cubitFor(
          MockPatientNotificationRemoteDataSource(),
        );
        addTearDown(loadedCubit.close);
        await tester.pumpWidget(
          _harness(
            NotificationsPage(
              key: UniqueKey(),
              cubit: loadedCubit,
              notificationService: _FakeNotificationService(
                NotificationPermissionStatus.granted,
              ),
              onOpenRoute: (_) {},
            ),
          ),
        );
        await tester.pumpAndSettle();
        final loadedHeight = tester
            .getSize(find.byType(NotificationTile).first)
            .height;

        expect(
          skeletonHeight,
          closeTo(loadedHeight, 2),
          reason: 'row height at width $width',
        );
      }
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
        final l10n = await _l10n(locale: locale);
        for (final (sizeName, size) in sizes) {
          final label = 'notifications ${locale.languageCode} $sizeName';
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = size;

          final loadedCubit = _cubitFor(
            MockPatientNotificationRemoteDataSource(),
          );
          addTearDown(loadedCubit.close);
          await tester.pumpWidget(
            _harness(
              NotificationsPage(
                key: UniqueKey(),
                cubit: loadedCubit,
                notificationService: _FakeNotificationService(
                  NotificationPermissionStatus.granted,
                ),
                onOpenRoute: (_) {},
                now: () => MockPatientNotificationRemoteDataSource.seededNow,
              ),
              locale: locale,
              textScaleFactor: 1.3,
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$label loaded');
          expect(find.byType(NotificationTile), findsWidgets, reason: label);
          expect(find.text(l10n.notificationsToday), findsOneWidget);

          final emptyCubit = _cubitFor(_EmptyRemote());
          addTearDown(emptyCubit.close);
          await tester.pumpWidget(
            _harness(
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
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$label empty');
          expect(find.text(l10n.notificationsEmptyTitle), findsOneWidget);
          expect(find.byKey(notificationsEmptyIllustrationKey), findsOneWidget);

          final pending = _PendingRemote();
          final loadingCubit = _cubitFor(pending);
          addTearDown(loadingCubit.close);
          await tester.pumpWidget(
            _harness(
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
            ),
          );
          await tester.pump();
          expect(tester.takeException(), isNull, reason: '$label loading');
          expect(find.byType(AppSkeleton), findsOneWidget);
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

final class _PendingRemote implements NotificationRemoteDataSource {
  final Completer<List<AppNotification>> gate =
      Completer<List<AppNotification>>();

  @override
  Future<List<AppNotification>> fetchNotifications() => gate.future;
}
