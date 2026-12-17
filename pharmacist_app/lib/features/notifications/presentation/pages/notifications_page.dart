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

/// Which slice of the inbox the filter chips show.
enum _NotificationFilter { all, unread, read }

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

class _NotificationsPageState extends State<NotificationsPage>
    with WidgetsBindingObserver {
  late final NotificationsCubit _cubit;
  late final LocalNotificationService _notificationService;
  NotificationPermissionStatus? _permission;
  _NotificationFilter _filter = _NotificationFilter.all;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _cubit = widget.cubit ?? serviceLocator<NotificationsCubit>()
      ..load();
    _notificationService =
        widget.notificationService ??
        serviceLocator<LocalNotificationService>();
    _checkPermission();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (widget.cubit == null) {
      _cubit.close();
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The user may have granted the permission in system settings; re-read
    // the status when they return so the banner cannot stay stale.
    if (state == AppLifecycleState.resumed) {
      _checkPermission();
    }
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
      _logWarning(
        'Notification permission check failed',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  void _logWarning(String message, {Object? error, StackTrace? stackTrace}) {
    if (serviceLocator.isRegistered<AppLogger>()) {
      serviceLocator<AppLogger>().warning(
        message,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> _onPermissionAction() async {
    try {
      if (_permission == NotificationPermissionStatus.permanentlyDenied) {
        final opened = await _notificationService.openNotificationSettings();
        if (!opened) {
          _logWarning('Opening notification settings failed');
        }
        return;
      }

      final result = await _notificationService.requestPermission();
      if (mounted) {
        setState(() => _permission = result);
      }
    } on Object catch (error, stackTrace) {
      _logWarning(
        'Notification permission action failed',
        error: error,
        stackTrace: stackTrace,
      );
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

  void _selectFilter(_NotificationFilter filter) {
    setState(() => _filter = filter);
  }

  /// Inbox totals for the filter chips, or null while the counts are unknown.
  ({int all, int unread, int read})? _filterCounts(NotificationsState state) {
    return switch (state) {
      NotificationsLoaded(:final notifications, :final unreadCount) => (
        all: notifications.length,
        unread: unreadCount,
        read: notifications.length - unreadCount,
      ),
      NotificationsEmpty() => (all: 0, unread: 0, read: 0),
      _ => null,
    };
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
          final counts = _filterCounts(state);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (_permission != null &&
                  _permission != NotificationPermissionStatus.granted) ...[
                const SizedBox(height: AppSpacing.sm),
                _permissionBanner(context),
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
                  message: l10n.notificationsMarkReadErrorMessage,
                  status: AppStatus.error,
                ),
              ],
              if (counts != null)
                _FilterChipsRow(
                  selected: _filter,
                  counts: counts,
                  onSelected: _selectFilter,
                ),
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
      NotificationsEmpty() => _emptyInbox(context, _filter),
      NotificationsError() => AppMessageState.error(
        title: l10n.stateErrorTitle,
        message: l10n.notificationsLoadErrorMessage,
        actionLabel: l10n.actionRetry,
        onActionPressed: _cubit.load,
      ),
      NotificationsLoaded(:final notifications) => _loadedSection(
        context,
        notifications,
        now,
      ),
    };
  }

  Widget _loadedSection(
    BuildContext context,
    List<AppNotification> notifications,
    DateTime now,
  ) {
    final visible = switch (_filter) {
      _NotificationFilter.all => notifications,
      _NotificationFilter.unread =>
        notifications
            .where((notification) => !notification.isRead)
            .toList(growable: false),
      _NotificationFilter.read =>
        notifications
            .where((notification) => notification.isRead)
            .toList(growable: false),
    };

    if (visible.isEmpty) {
      return _emptyInbox(context, _filter);
    }
    return _loadedList(context, visible, now);
  }

  Widget _emptyInbox(BuildContext context, _NotificationFilter filter) {
    final l10n = context.l10n;
    final (title, message) = switch (filter) {
      _NotificationFilter.all => (
        l10n.notificationsEmptyTitle,
        l10n.notificationsEmptyMessage,
      ),
      _NotificationFilter.unread => (
        l10n.notificationsEmptyUnreadTitle,
        l10n.notificationsEmptyUnreadMessage,
      ),
      _NotificationFilter.read => (
        l10n.notificationsEmptyReadTitle,
        l10n.notificationsEmptyReadMessage,
      ),
    };

    return _EmptyInbox(title: title, message: message);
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
          body: l10n.notificationsSkeletonBody,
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

  // Measured from the mockup: the explanatory line is capped at 315dp so it
  // keeps a readable measure on wide screens.
  static const double _messageMaxWidth = 315;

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
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _messageMaxWidth),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: AppTypography.bodyRegular.copyWith(
                  color: colors.textGrey,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The inbox filter chips: All, Unread and Read with their inbox totals.
///
/// Section-local: the row exists only on this screen, so it does not earn a
/// shared component yet.
class _FilterChipsRow extends StatelessWidget {
  const _FilterChipsRow({
    required this.selected,
    required this.counts,
    required this.onSelected,
  });

  final _NotificationFilter selected;
  final ({int all, int unread, int read}) counts;
  final ValueChanged<_NotificationFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final options = <(_NotificationFilter, String, int)>[
      (_NotificationFilter.all, l10n.notificationsFilterAll, counts.all),
      (
        _NotificationFilter.unread,
        l10n.notificationsFilterUnread,
        counts.unread,
      ),
      (_NotificationFilter.read, l10n.notificationsFilterRead, counts.read),
    ];

    return Semantics(
      label: l10n.notificationsFilterLabel,
      container: true,
      explicitChildNodes: true,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(top: AppSpacing.md),
        child: Row(
          children: <Widget>[
            for (var i = 0; i < options.length; i++) ...<Widget>[
              if (i > 0) const SizedBox(width: AppSpacing.xs),
              _FilterChip(
                label: options[i].$2,
                count: options[i].$3,
                selected: options[i].$1 == selected,
                onTap: () => onSelected(options[i].$1),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  // Measured from the chip design; no size token carries these values.
  static const double _pillMinHeight = 36;
  static const double _gap = 6;
  static const double _countSize = 24;

  // A darkening wash and a faint ring on the selected count capsule.
  static const Color _selectedCountFill = Color(0x380F2B29);
  static const Color _selectedCountRing = Color(0x1AFFFFFF);

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final countText = count > 99 ? '99+' : '$count';

    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: '$label $countText',
      onTap: onTap,
      child: ExcludeSemantics(
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.pill,
          // The painted pill keeps its 36dp design height; the 48dp floor is
          // the finger target around it.
          child: Container(
            constraints: const BoxConstraints(
              minWidth: AppDimensions.minTapTarget,
              minHeight: AppDimensions.minTapTarget,
            ),
            alignment: Alignment.center,
            child: Container(
              constraints: const BoxConstraints(minHeight: _pillMinHeight),
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.sm,
                _gap,
                _gap,
                _gap,
              ),
              decoration: BoxDecoration(
                color: selected ? colors.actionPrimary : colors.surfaceWhite,
                borderRadius: AppRadius.pill,
                border: Border.all(
                  color: selected ? colors.actionPrimary : colors.borderDefault,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    label,
                    maxLines: 1,
                    softWrap: false,
                    style: AppTypography.bodySemiBold.copyWith(
                      color: selected ? colors.textOnDark : colors.textAccent,
                    ),
                  ),
                  const SizedBox(width: _gap),
                  Container(
                    constraints: const BoxConstraints(
                      minWidth: _countSize,
                      minHeight: _countSize,
                    ),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: _gap),
                    decoration: BoxDecoration(
                      color: selected
                          ? _selectedCountFill
                          : colors.surfaceAccent,
                      borderRadius: AppRadius.pill,
                      border: Border.all(
                        color: selected
                            ? _selectedCountRing
                            : AppColors.primary200,
                      ),
                    ),
                    child: Text(
                      countText,
                      maxLines: 1,
                      softWrap: false,
                      style: AppTypography.captionSemiBold.copyWith(
                        color: selected ? colors.textOnDark : colors.textAccent,
                        fontFeatures: const <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
