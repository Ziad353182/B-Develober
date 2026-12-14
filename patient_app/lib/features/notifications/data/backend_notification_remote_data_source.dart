import 'package:dio/dio.dart';
import 'package:flutter_notification_kit/flutter_notification_kit.dart';

import '../../../core/config/app_config.dart';

/// Real remote placeholder behind the same interface as the mock.
///
/// Not registered anywhere yet: the composition root registers the mock
/// until the backend delivers the notifications contract.
///
/// TODO(backend): implement against the delivered contract. Needed exactly:
/// - the list endpoint (method and path) returning items with the fields
///   `id`, `title`, `body`, `type`, `relatedId`, `isRead`, `createdAt` and
///   `payload` that `AppNotification.fromJson` consumes;
/// - the mark-as-read endpoint (method, path and how the id is passed),
///   which today only updates the local cache through the kit repository;
/// - confirmation that account scoping comes from the auth token the Dio
///   interceptors already attach.
final class BackendNotificationRemoteDataSource
    implements NotificationRemoteDataSource {
  BackendNotificationRemoteDataSource({
    required this.dio,
    required this.config,
  });

  final Dio dio;
  final AppConfig config;

  @override
  Future<List<AppNotification>> fetchNotifications() async {
    // Referenced so wiring this class early fails loudly instead of
    // silently calling an empty base URL.
    final baseUrl = config.apiBaseUrl.isEmpty
        ? dio.options.baseUrl
        : config.apiBaseUrl;
    throw NotificationFetchException(
      'Notifications backend is not wired yet (base URL: $baseUrl).',
      statusCode: 501,
    );
  }
}
