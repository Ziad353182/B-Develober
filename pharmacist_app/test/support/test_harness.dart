import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacist_app/app/di/service_locator.dart';
import 'package:pharmacist_app/core/config/app_config.dart';
import 'package:pharmacist_app/core/localization/app_localization_config.dart';
import 'package:pharmacist_app/core/logging/app_logger.dart';
import 'package:pharmacist_app/core/presentation/widgets/widgets.dart';
import 'package:pharmacist_app/core/storage/secure_storage_service.dart';
import 'package:pharmacist_app/core/theme/app_theme.dart';
import 'package:pharmacist_app/core/theme/tokens/tokens.dart';
import 'package:pharmacist_app/l10n/generated/app_localizations.dart';

/// Loads the app's bundled ReadexPro faces so layout tests measure the real
/// glyph widths instead of the square-glyph test font.
Future<void> loadAppFonts() async {
  final loader = FontLoader('ReadexPro');
  for (final weight in <String>['Regular', 'Medium', 'SemiBold', 'Bold']) {
    loader.addFont(rootBundle.load('assets/fonts/ReadexPro-$weight.ttf'));
  }
  await loader.load();
}

/// Wraps [child] in the localisation and theming the application provides.
///
/// Every widget test goes through this, because a widget that reads
/// `context.appColors` or `context.l10n` throws without them — and because a
/// test that builds its own `MaterialApp` with `ThemeData()` is testing a
/// widget in a theme the app never uses.
///
/// [locale] defaults to Arabic: it is the product's primary language, so an
/// RTL layout is the default case and LTR is the variant.
Widget testHarness(
  Widget child, {
  Locale locale = AppLocalizationConfig.arabic,
  Size? surfaceSize,
  double textScaleFactor = 1,
  bool freshApp = false,
}) {
  final app = MaterialApp(
    // Only the matrix loops opt in: pumping combination after combination
    // in one test would otherwise reuse the Navigator (and any sheet route
    // left open on it) from the previous pump. Tests that pump again to
    // animate a widget need the opposite: the same app, updated.
    key: freshApp ? UniqueKey() : null,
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
        child: Scaffold(body: child),
      ),
    ),
  );

  if (surfaceSize == null) {
    return app;
  }

  return MediaQuery(
    data: MediaQueryData(size: surfaceSize),
    child: app,
  );
}

/// The translated strings for [locale], for asserting on a rendered label.
Future<AppLocalizations> loadLocalizations(Locale locale) =>
    AppLocalizations.delegate.load(locale);

/// Both supported locales, for a test that must pass in each.
const List<Locale> allLocales = AppLocalizationConfig.supportedLocales;

/// Finds the [AppIcon] rendering [icon].
///
/// The counterpart to `find.byIcon`, which only knows Flutter's font-based
/// `IconData` and so cannot see this app's SVG icons.
Finder findAppIcon(AppIconData icon) => find.byWidgetPredicate(
  (widget) => widget is AppIcon && widget.icon == icon,
  description: 'AppIcon(${icon.assetPath})',
);

/// Secure storage that keeps its values in a map.
///
/// The real one talks to the Keychain, which a unit test has no access to.
class InMemorySecureStorage implements SecureStorageService {
  final Map<String, String> values = <String, String>{};

  @override
  Future<void> clear() async => values.clear();

  @override
  Future<void> delete(String key) async => values.remove(key);

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;
}

/// A logger that records nothing, for tests that are not about logging.
class SilentLogger implements AppLogger {
  @override
  void debug(String message, {Object? context}) {}
  @override
  void info(String message, {Object? context}) {}
  @override
  void warning(String message, {Object? error, StackTrace? stackTrace}) {}
  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {}
}

/// Registers what `registerAuthModule` needs from the composition root.
///
/// The auth module reads `AppConfig` to decide whether there is a backend to
/// talk to, and builds its session store on secure storage. A test that
/// registers the module has to supply both. The base URL is left empty, so
/// the module wires the demo data source — which is what a router or widget
/// test wants anyway.
void registerAuthModuleDependencies() {
  serviceLocator
    ..registerSingleton<AppConfig>(
      const AppConfig(
        environment: 'test',
        apiBaseUrl: '',
        connectTimeout: Duration(seconds: 30),
        receiveTimeout: Duration(seconds: 30),
        enableVerboseLogging: false,
      ),
    )
    ..registerSingleton<SecureStorageService>(InMemorySecureStorage())
    ..registerSingleton<AppLogger>(SilentLogger());
}
