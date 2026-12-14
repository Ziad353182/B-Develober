import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_notification_kit/flutter_notification_kit.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di/service_locator.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/notification_type_registry.dart';

/// The patient inbox: every notification for the signed-in account.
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
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.notificationsTitle)),
      body: SafeArea(
        child: BlocBuilder<NotificationsCubit, NotificationsState>(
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
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: AppSpacing.md,
                    ),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: _UnreadBadge(
                        label: l10n.notificationsUnreadLabel(
                          unreadCount.toString(),
                        ),
                        count: unreadCount,
                      ),
                    ),
                  ),
                ],
                if (state case NotificationsLoaded(:final isStale)
                    when isStale) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.errorContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: <Widget>[
                          Icon(
                            Icons.cloud_off_outlined,
                            size: 18,
                            color: Theme.of(context)
                                .colorScheme
                                .onErrorContainer,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              l10n.notificationsStaleMessage,
                              style: TextStyle(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onErrorContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                if (state is NotificationsMarkAsReadFailed) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    child: Text(
                      state.message,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                ],
                Expanded(child: _stateBody(context, state)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _permissionBanner(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final permanentlyDenied =
        _permission == NotificationPermissionStatus.permanentlyDenied;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l10n.notificationsPermissionTitle,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(l10n.notificationsPermissionMessage),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              onPressed: _onPermissionAction,
              child: Text(
                permanentlyDenied
                    ? l10n.permissionOpenSettings
                    : l10n.notificationsPermissionAction,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stateBody(BuildContext context, NotificationsState state) {
    final l10n = AppLocalizations.of(context);

    return switch (state) {
      NotificationsInitial() || NotificationsLoading() => const Center(
        child: CircularProgressIndicator(),
      ),
      NotificationsEmpty() => Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                l10n.notificationsEmptyTitle,
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(l10n.notificationsEmptyMessage, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
      NotificationsError(:final message) => Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.md),
              FilledButton(
                onPressed: _cubit.load,
                child: Text(l10n.actionRetry),
              ),
            ],
          ),
        ),
      ),
      NotificationsLoaded(:final notifications) => ListView.separated(
        padding: const EdgeInsets.only(top: AppSpacing.md),
        itemCount: notifications.length,
        separatorBuilder: (context, index) =>
            const SizedBox(height: AppSpacing.xs),
        itemBuilder: (context, index) {
          final notification = notifications[index];

          return ListTile(
            title: Text(notification.title ?? l10n.notificationsTitle),
            subtitle: Text(notification.body),
            leading: const Icon(Icons.notifications_none),
            trailing: notification.isRead ? null : const _UnreadDot(),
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
    final colorScheme = Theme.of(context).colorScheme;

    return Semantics(
      label: label,
      child: Container(
        constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        decoration: BoxDecoration(
          color: colorScheme.error,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          count > 99 ? '99+' : '$count',
          textAlign: TextAlign.center,
          style: TextStyle(color: colorScheme.onError),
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
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.error,
      shape: BoxShape.circle,
    ),
  );
}
