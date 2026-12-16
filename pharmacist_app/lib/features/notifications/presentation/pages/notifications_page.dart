import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_notification_kit/flutter_notification_kit.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di/service_locator.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../../core/presentation/widgets/widgets.dart';
import '../../../../core/theme/tokens/tokens.dart';
import '../../domain/notification_type_registry.dart';

/// The pharmacist inbox: every notification for the signed-in account.
///
/// The kit cubit owns loading, the list and the unread count; this page
/// only renders its states and routes a tap through the validated type
/// registry, so an unknown type can mark itself read but can never
/// navigate anywhere.
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({
    this.cubit,
    this.notificationService,
    this.onOpenRoute,
    super.key,
  });

  /// Supplied by tests; resolved from the locator in the running app.
  final NotificationsCubit? cubit;

  /// Supplied by tests; resolved from the locator in the running app.
  final LocalNotificationService? notificationService;

  /// Opens a validated route. Supplied by the router.
  final ValueChanged<String>? onOpenRoute;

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
    final l10n = context.l10n;

    return AppScaffold(
      title: l10n.notificationsTitle,
      body: BlocBuilder<NotificationsCubit, NotificationsState>(
        bloc: _cubit,
        builder: (context, state) {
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
              Expanded(child: _stateBody(context, state)),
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

  Widget _stateBody(BuildContext context, NotificationsState state) {
    final l10n = context.l10n;

    return switch (state) {
      NotificationsInitial() || NotificationsLoading() => AppSkeleton(
        child: ListView.separated(
          padding: const EdgeInsets.only(top: AppSpacing.md),
          itemCount: 3,
          physics: const NeverScrollableScrollPhysics(),
          separatorBuilder: (context, index) =>
              const SizedBox(height: AppSpacing.xs),
          itemBuilder: (context, index) => const AppListTile(
            title: 'رسالة جديدة',
            subtitle: 'وصلتك رسالة جديدة الآن. افتحها لقراءة التفاصيل كاملة والرد عليها في الوقت المتاح.',
            leadingIcon: AppIcons.notification,
            showChevron: true,
          ),
        ),
      ),
      NotificationsEmpty() => AppMessageState.empty(
        title: l10n.notificationsEmptyTitle,
        message: l10n.notificationsEmptyMessage,
      ),
      NotificationsError(:final message) => AppMessageState.error(
        title: l10n.stateErrorTitle,
        message: message,
        actionLabel: l10n.actionRetry,
        onActionPressed: _cubit.load,
      ),
      NotificationsLoaded(:final notifications) => ListView.separated(
        padding: const EdgeInsets.only(top: AppSpacing.md),
        itemCount: notifications.length,
        separatorBuilder: (context, index) =>
            const SizedBox(height: AppSpacing.xs),
        itemBuilder: (context, index) {
          final notification = notifications[index];

          return AppListTile(
            title: notification.title ?? l10n.notificationsTitle,
            subtitle: notification.body,
            leadingIcon: AppIcons.notification,
            trailing: notification.isRead ? null : const _UnreadDot(),
            showChevron: true,
            onTap: () => _open(notification),
          );
        },
      ),
    };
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

class _UnreadDot extends StatelessWidget {
  const _UnreadDot();

  @override
  Widget build(BuildContext context) => Container(
    width: 8,
    height: 8,
    decoration: const BoxDecoration(
      color: AppColors.actionSecondary,
      shape: BoxShape.circle,
    ),
  );
}
