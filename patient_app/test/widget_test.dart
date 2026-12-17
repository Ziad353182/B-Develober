import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patient_app/core/localization/app_localization_config.dart';
import 'package:patient_app/features/splash/presentation/pages/splash_page.dart';
import 'package:patient_app/l10n/generated/app_localizations.dart';

/// Wraps [child] in the localisation and theming the application provides,
/// so a screen can be tested without starting the whole app.
Widget _harness(Widget child, {Locale locale = AppLocalizationConfig.arabic}) =>
    MaterialApp(
      locale: locale,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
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

  testWidgets('splash survives narrow phones, tablet and 1.3 text scale', (
    tester,
  ) async {
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    const sizes = <Size>[
      Size(320, 640),
      Size(360, 780),
      Size(375, 812),
      Size(768, 1024),
    ];
    for (final locale in AppLocalizationConfig.supportedLocales) {
      for (final size in sizes) {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        await tester.pumpWidget(
          MaterialApp(
            key: UniqueKey(),
            locale: locale,
            localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizationConfig.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(1.3)),
              child: child!,
            ),
            home: const SplashPage(),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: 'splash ${locale.languageCode} at $size',
        );
      }
    }
  });
}
