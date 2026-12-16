import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:package_info_plus/package_info_plus.dart';

/// The platforms the app is built for, as the backend names them.
enum AppPlatform {
  android('android'),
  ios('ios'),

  /// Anything else — a test, a desktop debug build. Sent as `unknown` rather
  /// than guessed, because the backend branches on this value.
  unknown('unknown');

  const AppPlatform(this.wireName);

  /// The value sent in `X-App-Platform`.
  final String wireName;
}

/// Identity of the running build.
///
/// Read once at startup and held, because the platform channel behind
/// `package_info_plus` is asynchronous and an interceptor cannot wait on it.
class AppInfo {
  const AppInfo({
    required this.version,
    required this.buildNumber,
    required this.packageName,
    required this.platform,
  });

  /// A fixed instance, for tests and for a build where the plugin is absent.
  factory AppInfo.unknown() => const AppInfo(
    version: '0.0.0',
    buildNumber: '0',
    packageName: 'unknown',
    platform: AppPlatform.unknown,
  );

  /// Reads the values from the bundle.
  static Future<AppInfo> load() async {
    final info = await PackageInfo.fromPlatform();
    return AppInfo(
      version: info.version,
      buildNumber: info.buildNumber,
      packageName: info.packageName,
      platform: currentPlatform,
    );
  }

  /// Marketing version, `1.4.2`.
  final String version;

  /// Build number, `57`. A string because iOS allows dotted build numbers.
  final String buildNumber;

  final String packageName;
  final AppPlatform platform;

  /// `1.4.2+57`, for a log line or an about screen.
  String get fullVersion => '$version+$buildNumber';

  /// The platform this build is running on.
  static AppPlatform get currentPlatform {
    if (kIsWeb) {
      return AppPlatform.unknown;
    }
    if (Platform.isAndroid) {
      return AppPlatform.android;
    }
    if (Platform.isIOS) {
      return AppPlatform.ios;
    }
    return AppPlatform.unknown;
  }
}
