import 'dart:ui' show SemanticsAction;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patient_app/core/localization/app_localization_config.dart';
import 'package:patient_app/core/presentation/widgets/widgets.dart';
import 'package:patient_app/core/theme/app_theme.dart';
import 'package:patient_app/core/theme/tokens/tokens.dart';
import 'package:patient_app/l10n/generated/app_localizations.dart';

Widget _harness(Widget child) => MaterialApp(
  locale: AppLocalizationConfig.arabic,
  theme: AppTheme.light,
  localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
    AppLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ],
  supportedLocales: AppLocalizationConfig.supportedLocales,
  home: Scaffold(body: Center(child: child)),
);

void main() {
  testWidgets('banner action is a full-size button with button semantics', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var taps = 0;

    await tester.pumpWidget(
      _harness(
        AppStatusBanner(
          message: 'm',
          status: AppStatus.info,
          actionLabel: 'فتح الإعدادات',
          onActionPressed: () => taps++,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final node = tester.getSemantics(find.bySemanticsLabel('فتح الإعدادات'));
    expect(node.flagsCollection.isButton, isTrue);
    expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    final size = tester.getSize(find.bySemanticsLabel('فتح الإعدادات'));
    expect(size.width, greaterThanOrEqualTo(AppDimensions.minTapTarget));
    expect(size.height, greaterThanOrEqualTo(AppDimensions.minTapTarget));

    await tester.tap(find.bySemanticsLabel('فتح الإعدادات'));
    expect(taps, 1);
    handle.dispose();
  });

  testWidgets('banner dismiss is a full-size labelled button', (tester) async {
    final handle = tester.ensureSemantics();
    var dismissed = 0;
    final l10n = await AppLocalizations.delegate.load(
      AppLocalizationConfig.arabic,
    );

    await tester.pumpWidget(
      _harness(
        AppStatusBanner(
          message: 'm',
          status: AppStatus.warning,
          onDismiss: () => dismissed++,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final node = tester.getSemantics(find.bySemanticsLabel(l10n.actionClose));
    expect(node.flagsCollection.isButton, isTrue);
    expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    final size = tester.getSize(find.byType(AppIconButton));
    expect(size.width, greaterThanOrEqualTo(AppDimensions.minTapTarget));
    expect(size.height, greaterThanOrEqualTo(AppDimensions.minTapTarget));

    await tester.tap(find.byType(AppIconButton));
    expect(dismissed, 1);
    handle.dispose();
  });
}
