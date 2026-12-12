import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacist_app/core/localization/app_localization_config.dart';
import 'package:pharmacist_app/features/splash/presentation/pages/splash_page.dart';
import 'package:pharmacist_app/l10n/generated/app_localizations.dart';

/// Wraps [child] in the localisation and theming the application provides,
/// so a screen can be tested without starting the whole app.
Widget _harness(Widget child, {Locale locale = AppLocalizationConfig.arabic}) =>
    MaterialApp(
      locale: locale,
      localizationsDelegates: const <LocalizationsDelegate<Object>>[
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: AppLocalizationConfig.supportedLocales,
      home: child,
    );

void main() {
  testWidgets('entry point renders the Arabic title right to left', (
    tester,
  ) async {
    await tester.pumpWidget(_harness(const SplashPage()));
    await tester.pumpAndSettle();

    final localizations = await AppLocalizations.delegate.load(
      AppLocalizationConfig.arabic,
    );

    expect(find.text(localizations.appTitle), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(SplashPage))),
      TextDirection.rtl,
    );
  });

  testWidgets('entry point renders the English title left to right', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(const SplashPage(), locale: AppLocalizationConfig.english),
    );
    await tester.pumpAndSettle();

    final localizations = await AppLocalizations.delegate.load(
      AppLocalizationConfig.english,
    );

    expect(find.text(localizations.appTitle), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(SplashPage))),
      TextDirection.ltr,
    );
  });
}
