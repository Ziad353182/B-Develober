import '../logging/app_logger.dart';

/// A notification as the application consumes it, independent of the vendor
/// that delivered it.
class PushMessage {
  const PushMessage({
    required this.data,
    this.title,
    this.body,
    this.messageId,
  });

  final Map<String, dynamic> data;
  final String? title;
  final String? body;
  final String? messageId;

  /// Deep link target agreed with the backend, used to open the related
  /// order, invoice or request when the notification is tapped.
  String? get route {
    final value = data['route'];
    return value is String ? value : null;
  }
}

/// Contract for receiving push notifications on Android and iOS.
///
/// The provider is not chosen yet, so the application depends on this
/// interface only. Swapping in the real implementation is then a single
/// registration change in the composition root.
abstract interface class PushNotificationService {
  /// Prepares the service. Does not request the notification permission:
  /// that is asked for in context, when the feature that needs it is shown.
  Future<void> initialize();

  /// Device token to register against the signed in account.
  Future<String?> deviceToken();

  /// Emits whenever the token is rotated by the platform.
  Stream<String> get onTokenRefresh;

  /// Emits messages delivered while the application is in the foreground.
  Stream<PushMessage> get onMessage;

  /// Emits the message whose notification the user tapped.
  Stream<PushMessage> get onNotificationOpened;
}

/// Inactive implementation used until the provider is configured.
///
/// It keeps the application runnable and the composition root complete,
/// while making the absence of a provider visible in the logs.
class NoopPushNotificationService implements PushNotificationService {
  const NoopPushNotificationService(this._logger);

  final AppLogger _logger;

  @override
  Future<void> initialize() async {
    _logger.info(
      'Push notifications are not configured; no provider is registered.',
    );
  }

  @override
  Future<String?> deviceToken() async => null;

  @override
  Stream<String> get onTokenRefresh => const Stream<String>.empty();

  @override
  Stream<PushMessage> get onMessage => const Stream<PushMessage>.empty();

  @override
  Stream<PushMessage> get onNotificationOpened =>
      const Stream<PushMessage>.empty();
}
