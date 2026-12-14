import 'package:dio/dio.dart';

import '../../app_info/app_info.dart';

/// Identifies the client on every request.
///
/// The backend needs these to serve the force-update gate, to attribute a bug
/// report to a build, and to branch when one platform needs a different
/// payload. They are sent on every request rather than only on the version
/// check, because the request that reveals a version-specific bug is rarely the
/// one that asked about versions.
///
/// Nothing identifying the device or the user goes here: no device id, no
/// model, no advertising identifier. The app ships crash reporting without
/// analytics, and a header is not the place to work around that.
class ClientInfoInterceptor extends Interceptor {
  const ClientInfoInterceptor(this._appInfo);

  final AppInfo _appInfo;

  static const String versionHeader = 'X-App-Version';
  static const String buildHeader = 'X-App-Build';
  static const String platformHeader = 'X-App-Platform';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers
      ..putIfAbsent(versionHeader, () => _appInfo.version)
      ..putIfAbsent(buildHeader, () => _appInfo.buildNumber)
      ..putIfAbsent(platformHeader, () => _appInfo.platform.wireName);
    handler.next(options);
  }
}
