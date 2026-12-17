import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacist_app/core/localization/app_formatters.dart';
import 'package:pharmacist_app/core/presentation/widgets/widgets.dart';
import 'package:pharmacist_app/core/theme/tokens/tokens.dart';
import 'package:pharmacist_app/features/patient_request/domain/patient_request.dart';
import 'package:pharmacist_app/features/patient_request/presentation/widgets/chosen_order_timeline.dart';

import '../../../support/test_harness.dart';

ChosenOrder _orderWithTimeline(List<OrderTimelineEntry> timeline) =>
    ChosenOrder(
      request: PatientRequest(
        id: 'req-001',
        createdAt: DateTime.utc(2026, 12, 14, 9),
        responseDeadline: DateTime.utc(2026, 12, 14, 11),
        area: 'مدينة نصر',
        distanceKm: 1.8,
        status: RequestStatus.preparing,
      ),
      patientName: 'أحمد محمود',
      patientPhone: '01001234567',
      patientAddress: 'شارع الطيران، مدينة نصر، القاهرة',
      latitude: 30.0611,
      longitude: 31.3265,
      timeline: timeline,
    );

void main() {
  testWidgets('stamps today as today and an earlier step with its date', (
    tester,
  ) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day, 11, 7);
    // A different clock time as well as a different day, so a "today" label
    // borrowed from the other step cannot match by coincidence.
    final earlier = today.subtract(const Duration(days: 3, hours: 2));
    final l10n = await loadLocalizations(const Locale('ar'));
    const formatters = AppFormatters(Locale('ar'));

    await tester.pumpWidget(
      testHarness(
        SingleChildScrollView(
          child: ChosenOrderTimeline(
            order: _orderWithTimeline(<OrderTimelineEntry>[
              OrderTimelineEntry(status: RequestStatus.chosen, at: earlier),
              OrderTimelineEntry(status: RequestStatus.preparing, at: today),
            ]),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text(formatters.dateTime(earlier)), findsOneWidget);
    expect(l10n.orderTodayAt(formatters.time(today)), isNotEmpty);
    expect(
      find.text(l10n.orderTodayAt(formatters.time(today))),
      findsOneWidget,
    );
    // The earlier step must never be stamped as if it happened today.
    expect(
      find.text(l10n.orderTodayAt(formatters.time(earlier))),
      findsNothing,
    );
  });

  testWidgets('draws 32 steps, 30 connectors and a trailing spacer', (
    tester,
  ) async {
    await tester.pumpWidget(
      testHarness(
        SingleChildScrollView(
          child: ChosenOrderTimeline(
            order: _orderWithTimeline(<OrderTimelineEntry>[
              OrderTimelineEntry(
                status: RequestStatus.chosen,
                at: DateTime.now(),
              ),
            ]),
          ),
        ),
      ),
    );
    await tester.pump();

    // Four 62dp rows: a 32 circle plus 30 of connector or trailing spacer.
    expect(tester.getSize(find.byType(ChosenOrderTimeline)).height, 4 * 62);

    final circles = find.descendant(
      of: find.byType(ChosenOrderTimeline),
      matching: find.byWidgetPredicate(
        (w) =>
            w is Container &&
            w.decoration is BoxDecoration &&
            (w.decoration! as BoxDecoration).shape == BoxShape.circle,
      ),
    );
    expect(circles, findsNWidgets(4));
    for (var i = 0; i < 4; i++) {
      expect(tester.getSize(circles.at(i)), const Size(32, 32));
    }

    final done =
        tester.widget<Container>(circles.first).decoration! as BoxDecoration;
    expect(done.color, AppColors.actionPrimaryTint);
    expect((done.border! as Border).top.color, AppColors.borderBrand);
    expect(
      (done.border! as Border).top.width,
      AppDimensions.emphasisBorderWidth,
    );

    final pending =
        tester.widget<Container>(circles.at(1)).decoration! as BoxDecoration;
    expect(pending.color, AppColors.surfaceGrey);
    expect(pending.border, isNull);

    final clockIcons = find.descendant(
      of: find.byType(ChosenOrderTimeline),
      matching: findAppIcon(AppIcons.clock),
    );
    expect(
      tester
          .widgetList<AppIcon>(clockIcons)
          .every((icon) => icon.color == AppColors.iconGrey),
      isTrue,
    );

    final connectors = find.descendant(
      of: find.byType(ChosenOrderTimeline),
      matching: find.byWidgetPredicate(
        (w) =>
            w is Container &&
            w.constraints ==
                const BoxConstraints.tightFor(width: 2, height: 30) &&
            w.color == AppColors.borderDefault,
      ),
    );
    expect(connectors, findsNWidgets(3));
  });
}
