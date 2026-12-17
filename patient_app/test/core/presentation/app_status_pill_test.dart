import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patient_app/core/localization/app_localization_config.dart';
import 'package:patient_app/core/presentation/widgets/widgets.dart';
import 'package:patient_app/core/theme/app_theme.dart';
import 'package:patient_app/core/theme/tokens/tokens.dart';
import 'package:patient_app/l10n/generated/app_localizations.dart';

Widget _harness(Widget child, {double textScaleFactor = 1}) => MaterialApp(
  locale: AppLocalizationConfig.arabic,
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
      child: Scaffold(body: Center(child: child)),
    ),
  ),
);

void main() {
  testWidgets('pill and chip grow to fit their text at 2x text scale', (
    tester,
  ) async {
    const label = 'قيد التجهيز';
    await tester.pumpWidget(
      _harness(
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AppStatusPill(label: label, status: AppStatus.success),
            SizedBox(height: 8),
            AppStatusPill.chip(label: label, status: AppStatus.success),
          ],
        ),
        textScaleFactor: 2,
      ),
    );
    await tester.pumpAndSettle();

    double paintedTextHeight(TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(text: label, style: style),
        textDirection: TextDirection.rtl,
        textScaler: const TextScaler.linear(2),
      )..layout();
      return painter.height;
    }

    final pill = tester.getSize(find.byType(AppStatusPill).at(0));
    final chip = tester.getSize(find.byType(AppStatusPill).at(1));
    expect(
      pill.height,
      greaterThanOrEqualTo(paintedTextHeight(AppTypography.captionMedium)),
    );
    expect(
      chip.height,
      greaterThanOrEqualTo(paintedTextHeight(AppTypography.captionRegular)),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('pill keeps its designed height at 1x text scale', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AppStatusPill(label: 'قيد التجهيز', status: AppStatus.success),
            SizedBox(height: 8),
            AppStatusPill.chip(label: 'قيد التجهيز', status: AppStatus.success),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.getSize(find.byType(AppStatusPill).at(0)).height,
      AppDimensions.statusPillHeight,
    );
    expect(
      tester.getSize(find.byType(AppStatusPill).at(1)).height,
      AppDimensions.chipHeight,
    );
  });
}
