import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacist_app/core/presentation/widgets/widgets.dart';
import 'package:pharmacist_app/core/theme/tokens/tokens.dart';

import '../../support/test_harness.dart';

void main() {
  testWidgets('pill and chip grow to fit their text at 2x text scale', (
    tester,
  ) async {
    const label = 'قيد التجهيز';
    await tester.pumpWidget(
      testHarness(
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
      testHarness(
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
