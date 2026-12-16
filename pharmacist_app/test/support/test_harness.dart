import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacist_app/core/localization/app_localization_config.dart';
import 'package:pharmacist_app/core/presentation/widgets/widgets.dart';
import 'package:pharmacist_app/core/theme/app_theme.dart';
import 'package:pharmacist_app/core/theme/tokens/tokens.dart';
import 'package:pharmacist_app/l10n/generated/app_localizations.dart';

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
