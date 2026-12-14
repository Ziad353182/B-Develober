import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacist_app/core/localization/app_localization_config.dart';
import 'package:pharmacist_app/features/splash/presentation/pages/splash_page.dart';

import 'support/test_harness.dart';

void main() {
  testWidgets('the entry screen renders the Arabic title right to left', (
    tester,
  ) async {
    // Arabic is the product's primary language, so this is the default case
    // rather than a variant.
    await tester.pumpWidget(testHarness(const SplashPage()));
    await tester.pumpAndSettle();

    final l10n = await loadLocalizations(AppLocalizationConfig.arabic);

    expect(find.text(l10n.appTitle), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(SplashPage))),
      TextDirection.rtl,
    );
  });

  testWidgets('the entry screen renders the English title left to right', (
    tester,
  ) async {
    await tester.pumpWidget(
      testHarness(const SplashPage(), locale: AppLocalizationConfig.english),
    );
    await tester.pumpAndSettle();

    final l10n = await loadLocalizations(AppLocalizationConfig.english);

    expect(find.text(l10n.appTitle), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(SplashPage))),
      TextDirection.ltr,
    );
  });
}
