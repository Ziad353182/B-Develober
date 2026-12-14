import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacist_app/core/presentation/widgets/widgets.dart';
import 'package:pharmacist_app/core/theme/tokens/tokens.dart';

import '../../support/test_harness.dart';

void main() {
  for (final locale in allLocales) {
    group('in ${locale.languageCode}', () {
      testWidgets('renders its label and calls back on a tap', (tester) async {
        var taps = 0;

        await tester.pumpWidget(
          testHarness(
            AppButton.filled(label: 'إرسال', onPressed: () => taps++),
            locale: locale,
          ),
        );

        expect(find.text('إرسال'), findsOneWidget);

        await tester.tap(find.byType(AppButton));
        await tester.pump();

        expect(taps, 1);
      });

      testWidgets('loading replaces the label and BLOCKS the tap', (
        tester,
      ) async {
        // The behaviour the widget exists for: a button that looks busy but
        // still accepts taps is how one order gets accepted twice, and the
        // idempotency key does not help because two taps are two requests.
        var taps = 0;

        await tester.pumpWidget(
          testHarness(
            AppButton.filled(
              label: 'إرسال',
              isLoading: true,
              onPressed: () => taps++,
            ),
            locale: locale,
          ),
        );

        expect(find.text('إرسال'), findsNothing);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);

        await tester.tap(find.byType(AppButton));
        await tester.pump();

        expect(taps, 0);
      });
    });
  }

  testWidgets('a null callback disables it', (tester) async {
    await tester.pumpWidget(
      testHarness(const AppButton.filled(label: 'Send', onPressed: null)),
    );

    final semantics = tester.getSemantics(find.byType(AppButton));

    expect(semantics.flagsCollection.isEnabled, Tristate.isFalse);
  });

  testWidgets('isEnabled false blocks the tap too', (tester) async {
    var taps = 0;

    await tester.pumpWidget(
      testHarness(
        AppButton.filled(
          label: 'Send',
          isEnabled: false,
          onPressed: () => taps++,
        ),
      ),
    );

    await tester.tap(find.byType(AppButton));
    await tester.pump();

    expect(taps, 0);
  });

  testWidgets('each size is the height the design defines', (tester) async {
    for (final size in AppButtonSize.values) {
      await tester.pumpWidget(
        testHarness(
          AppButton.filled(label: 'Send', size: size, onPressed: () {}),
        ),
      );

      expect(
        tester.getSize(find.byType(AppButton)).height,
        size.height,
        reason: size.name,
      );
    }
  });

  testWidgets('renders leading and trailing icons', (tester) async {
    await tester.pumpWidget(
      testHarness(
        AppButton.outline(
          label: 'Refresh',
          leadingIcon: AppIcons.refresh,
          trailingIcon: AppIcons.chevronEnd,
          onPressed: () {},
        ),
      ),
    );

    expect(findAppIcon(AppIcons.refresh), findsOneWidget);
    expect(findAppIcon(AppIcons.chevronEnd), findsOneWidget);
  });

  testWidgets('the danger variant is not the primary colour', (tester) async {
    // So a destructive action can never be the inviting green one.
    await tester.pumpWidget(
      testHarness(
        Column(
          children: <Widget>[
            AppButton.danger(label: 'Delete', onPressed: () {}),
            AppButton.filled(label: 'Save', onPressed: () {}),
          ],
        ),
      ),
    );

    final materials = tester
        .widgetList<Material>(
          find.descendant(
            of: find.byType(AppButton),
            matching: find.byType(Material),
          ),
        )
        .toList();

    expect(materials.first.color, AppColors.statusErrorBase);
    expect(materials.last.color, AppColors.actionPrimary);
  });

  testWidgets('is announced as a button with its label', (tester) async {
    await tester.pumpWidget(
      testHarness(
        // The harness is Arabic by default; this is the RTL case.
        AppButton.filled(label: 'إرسال', onPressed: () {}),
      ),
    );

    final semantics = tester.getSemantics(find.byType(AppButton));

    expect(semantics.label, 'إرسال');
    expect(semantics.flagsCollection.isButton, isTrue);
  });
}
