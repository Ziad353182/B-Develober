import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_notification_kit/flutter_notification_kit.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di/service_locator.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../../core/presentation/widgets/widgets.dart';
import '../../../../core/theme/tokens/tokens.dart';
import '../../domain/notification_type_registry.dart';
import '../widgets/notification_tile.dart';

/// Key of the empty-inbox illustration, for widget tests.
const Key notificationsEmptyIllustrationKey = ValueKey(
  'notifications-empty-illustration',
);

/// A day's slice of the inbox, shown under one localized header.
class NotificationDayGroup {
  const NotificationDayGroup({required this.day, required this.items});

  final DateTime day;
  final List<AppNotification> items;
}

/// The pharmacist inbox: every notification for the signed-in account.
///
/// The kit cubit owns loading, the list and the unread count; this page
/// only renders its states and routes a tap through the validated type
/// registry, so an unknown type can mark itself read but can never
/// navigate anywhere. Rows are grouped by local calendar day and show a
/// relative timestamp; the inbox is a presentation layer over cubit state.
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({
    this.cubit,
    this.notificationService,
    this.onOpenRoute,
    this.now,
    super.key,
  });

  /// Supplied by tests; resolved from the locator in the running app.
  final NotificationsCubit? cubit;

  /// Supplied by tests; resolved from the locator in the running app.
  final LocalNotificationService? notificationService;

  /// Opens a validated route. Supplied by the router.
  final ValueChanged<String>? onOpenRoute;

  /// Clock used for day groups and relative times. Supplied by tests so the
  /// labels stay deterministic; defaults to [DateTime.now].
  final DateTime Function()? now;

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  late final NotificationsCubit _cubit;
  late final LocalNotificationService _notificationService;
  NotificationPermissionStatus? _permission;

  @override
  void initState() {
    super.initState();
    _cubit = widget.cubit ?? serviceLocator<NotificationsCubit>()
      ..load();
    _notificationService =
        widget.notificationService ??
        serviceLocator<LocalNotificationService>();
    _checkPermission();
  }

  @override
  void dispose() {
    if (widget.cubit == null) {
      _cubit.close();
    }
    super.dispose();
  }

  Future<void> _checkPermission() async {
    try {
      final status = await _notificationService.permissionStatus();
      if (mounted) {
        setState(() => _permission = status);
      }
    } on Object catch (error, stackTrace) {
      // A passive check failure leaves the banner hidden instead of
      // surfacing as an unhandled error from initState.
      if (serviceLocator.isRegistered<AppLogger>()) {
        serviceLocator<AppLogger>().warning(
          'Notification permission check failed',
          error: error,
          stackTrace: stackTrace,
        );
      }
    }
  }

  Future<void> _onPermissionAction() async {
    if (_permission == NotificationPermissionStatus.permanentlyDenied) {
      await _notificationService.openNotificationSettings();
      return;
    }

    final result = await _notificationService.requestPermission();
    if (mounted) {
      setState(() => _permission = result);
    }
  }

  void _open(AppNotification notification) {
    // Navigation does not wait for the read write: a failure stays on the
    // cubit and shows as a banner when the user returns to this inbox.
    _cubit.markAsRead(notification.id);
    final route = NotificationTypeRegistry.routeFor(
      type: notification.type,
      relatedId: notification.relatedId,
    );
    if (route != null) {
      widget.onOpenRoute?.call(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: context.l10n.notificationsTitle,
      body: BlocBuilder<NotificationsCubit, NotificationsState>(
        bloc: _cubit,
        builder: (context, state) {
          final l10n = context.l10n;
          final now = (widget.now ?? DateTime.now)();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (_permission != null &&
                  _permission != NotificationPermissionStatus.granted) ...[
                const SizedBox(height: AppSpacing.sm),
                _permissionBanner(context),
              ],
              if (state case NotificationsLoaded(:final unreadCount)
                  when unreadCount > 0) ...[
                const SizedBox(height: AppSpacing.md),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: _UnreadBadge(
                    label: l10n.notificationsUnreadLabel(
                      unreadCount.toString(),
                    ),
                    count: unreadCount,
                  ),
                ),
              ],
              if (state case NotificationsLoaded(:final isStale)
                  when isStale) ...[
                const SizedBox(height: AppSpacing.sm),
                AppStatusBanner(
                  message: l10n.notificationsStaleMessage,
                  status: AppStatus.warning,
                ),
              ],
              if (state is NotificationsMarkAsReadFailed) ...[
                const SizedBox(height: AppSpacing.sm),
                AppStatusBanner(
                  message: state.message,
                  status: AppStatus.error,
                ),
              ],
              Expanded(child: _stateBody(context, state, now)),
            ],
          );
        },
      ),
    );
  }

  Widget _permissionBanner(BuildContext context) {
    final l10n = context.l10n;
    final permanentlyDenied =
        _permission == NotificationPermissionStatus.permanentlyDenied;

    return AppStatusBanner(
      title: l10n.notificationsPermissionTitle,
      message: l10n.notificationsPermissionMessage,
      status: AppStatus.info,
      actionLabel: permanentlyDenied
          ? l10n.permissionOpenSettings
          : l10n.notificationsPermissionAction,
      onActionPressed: _onPermissionAction,
    );
  }

  Widget _stateBody(
    BuildContext context,
    NotificationsState state,
    DateTime now,
  ) {
    final l10n = context.l10n;

    return switch (state) {
      NotificationsInitial() ||
      NotificationsLoading() => _loadingSkeleton(context),
      NotificationsEmpty() => _EmptyInbox(
        title: l10n.notificationsEmptyTitle,
        message: l10n.notificationsEmptyMessage,
      ),
      NotificationsError(:final message) => AppMessageState.error(
        title: l10n.stateErrorTitle,
        message: message,
        actionLabel: l10n.actionRetry,
        onActionPressed: _cubit.load,
      ),
      NotificationsLoaded(:final notifications) => _loadedList(
        context,
        notifications,
        now,
      ),
    };
  }

  Widget _loadingSkeleton(BuildContext context) {
    final l10n = context.l10n;

    return AppSkeleton(
      child: ListView.separated(
        padding: const EdgeInsets.only(
          top: AppSpacing.md,
          bottom: AppSpacing.xl,
        ),
        itemCount: 3,
        physics: const NeverScrollableScrollPhysics(),
        separatorBuilder: (context, index) =>
            const SizedBox(height: AppSpacing.xs),
        itemBuilder: (context, index) => NotificationTile(
          title: l10n.notificationsTitle,
          body:
              'وصلتك رسالة جديدة الآن. افتحها لقراءة التفاصيل كاملة والرد '
              'عليها في الوقت المتاح.',
          relativeTime: l10n.notificationsJustNow,
          icon: AppIcons.notification,
          iconBackground: AppColors.surfaceGrey,
          iconForeground: AppColors.iconGrey,
          isUnread: true,
          unreadSemanticLabel: l10n.notificationsUnreadMarker,
        ),
      ),
    );
  }

  Widget _loadedList(
    BuildContext context,
    List<AppNotification> notifications,
    DateTime now,
  ) {
    final groups = groupNotificationsByDay(notifications, now);

    return ListView.builder(
      padding: const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.xl),
      itemCount: groups.length,
      itemBuilder: (context, index) {
        final group = groups[index];
        return Padding(
          padding: EdgeInsets.only(
            bottom: index == groups.length - 1 ? 0 : AppSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: Semantics(
                  header: true,
                  child: Text(
                    dayLabel(context, group.day, now),
                    style: AppTypography.captionSemiBold.copyWith(
                      color: context.appColors.textGrey,
                    ),
                  ),
                ),
              ),
              for (var i = 0; i < group.items.length; i++) ...<Widget>[
                if (i > 0) const SizedBox(height: AppSpacing.xs),
                _notificationTile(context, group.items[i], now),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _notificationTile(
    BuildContext context,
    AppNotification notification,
    DateTime now,
  ) {
    final l10n = context.l10n;
    final visual = _visualForType(notification.type);

    return NotificationTile(
      title: notification.title ?? l10n.notificationsTitle,
      body: notification.body,
      relativeTime: relativeTimeLabel(context, notification.createdAt, now),
      icon: visual.icon,
      iconBackground: visual.background,
      iconForeground: visual.foreground,
      isUnread: !notification.isRead,
      unreadSemanticLabel: l10n.notificationsUnreadMarker,
      onTap: () => _open(notification),
    );
  }
}

/// Groups [notifications] by local calendar day, newest first.
///
/// The cubit already returns newest first; sorting here keeps day groups
/// contiguous even if a remote source returns items in another order.
List<NotificationDayGroup> groupNotificationsByDay(
  List<AppNotification> notifications,
  DateTime now,
) {
  final sorted = List<AppNotification>.of(notifications)
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  final groups = <NotificationDayGroup>[];

  for (final notification in sorted) {
    final day = _localDay(notification.createdAt);
    if (groups.isNotEmpty && groups.last.day == day) {
      groups.last.items.add(notification);
    } else {
      groups.add(
        NotificationDayGroup(day: day, items: <AppNotification>[notification]),
      );
    }
  }

  return groups;
}

/// The localized header for a local calendar [day].
String dayLabel(BuildContext context, DateTime day, DateTime now) {
  final l10n = context.l10n;
  final today = _localDay(now);

  if (day == today) {
    return l10n.notificationsToday;
  }
  final yesterday = DateTime(today.year, today.month, today.day - 1);
  if (day == yesterday) {
    return l10n.notificationsYesterday;
  }
  return MaterialLocalizations.of(context).formatMediumDate(day);
}

/// A relative label for [createdAt] against [now].
String relativeTimeLabel(
  BuildContext context,
  DateTime createdAt,
  DateTime now,
) {
  final l10n = context.l10n;
  final difference = now.difference(createdAt);
  final elapsed = difference.isNegative ? Duration.zero : difference;

  if (elapsed.inMinutes < 1) {
    return l10n.notificationsJustNow;
  }
  if (elapsed.inHours < 1) {
    return l10n.notificationsMinutesAgo(elapsed.inMinutes);
  }
  if (elapsed.inDays < 1) {
    return l10n.notificationsHoursAgo(elapsed.inHours);
  }
  return l10n.notificationsDaysAgo(elapsed.inDays);
}

DateTime _localDay(DateTime value) {
  final local = value.toLocal();
  return DateTime(local.year, local.month, local.day);
}

({AppIconData icon, Color background, Color foreground}) _visualForType(
  String type,
) => switch (type) {
  'account_status' => (
    icon: AppIcons.profile,
    background: AppColors.actionPrimaryTint,
    foreground: AppColors.iconAccent,
  ),
  'order_confirmed' => (
    icon: AppIcons.prescription,
    background: AppColors.actionPrimaryTint,
    foreground: AppColors.iconAccent,
  ),
  'order_rejected' => (
    icon: AppIcons.error,
    background: AppColors.statusErrorBackground,
    foreground: AppColors.statusErrorBase,
  ),
  'order_quantities_updated' => (
    icon: AppIcons.checklist,
    background: AppColors.actionPrimaryTint,
    foreground: AppColors.iconAccent,
  ),
  'order_status_changed' => (
    icon: AppIcons.package,
    background: AppColors.actionPrimaryTint,
    foreground: AppColors.iconAccent,
  ),
  'cart_price_changed' => (
    icon: AppIcons.cart,
    background: AppColors.surfaceSecondaryTint,
    foreground: AppColors.actionSecondary,
  ),
  'product_back_in_stock' => (
    icon: AppIcons.package,
    background: AppColors.surfaceSecondaryTint,
    foreground: AppColors.actionSecondary,
  ),
  'promotion' => (
    icon: AppIcons.offer,
    background: AppColors.surfaceSecondaryTint,
    foreground: AppColors.actionSecondary,
  ),
  'dispute_reply' => (
    icon: AppIcons.chat,
    background: AppColors.actionPrimaryTint,
    foreground: AppColors.iconAccent,
  ),
  'system_alert' => (
    icon: AppIcons.notification,
    background: AppColors.surfaceSecondaryTint,
    foreground: AppColors.actionSecondary,
  ),
  _ => (
    icon: AppIcons.notification,
    background: AppColors.surfaceGrey,
    foreground: AppColors.iconGrey,
  ),
};

/// The empty inbox: an illustration, a title and a neutral explanatory line.
class _EmptyInbox extends StatelessWidget {
  const _EmptyInbox({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Semantics(
              label: title,
              image: true,
              child: ExcludeSemantics(
                child: SvgPicture.asset(
                  AppImages.notificationsEmpty,
                  key: notificationsEmptyIllustrationKey,
                  width: 200,
                  height: 160,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTypography.subtitleLarge.copyWith(
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTypography.bodyRegular.copyWith(color: colors.textGrey),
            ),
          ],
        ),
      ),
    );
  }
}

/// The unread count, drawn from cubit state and labelled for screen readers.
class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge({required this.label, required this.count});

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      child: Container(
        constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
        decoration: const BoxDecoration(
          color: AppColors.actionSecondary,
          borderRadius: AppRadius.allFull,
        ),
        child: Text(
          count > 99 ? '99+' : '$count',
          textAlign: TextAlign.center,
          style: AppTypography.captionSmallSemiBold.copyWith(
            color: AppColors.textOnDark,
          ),
        ),
      ),
    );
  }
}
