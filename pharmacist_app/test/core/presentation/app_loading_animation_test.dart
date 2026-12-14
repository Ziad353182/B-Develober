import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacist_app/core/presentation/widgets/widgets.dart';

import '../../support/test_harness.dart';

void main() {
  /// The scene is the basket plus the seven medicines that fall into it.
  const expectedSprites = 8;

  group('renders', () {
    for (final locale in allLocales) {
      testWidgets('in ${locale.languageCode}', (tester) async {
        await tester.pumpWidget(
          testHarness(const AppLoadingAnimation(), locale: locale),
        );

        expect(find.byType(AppLoadingAnimation), findsOneWidget);
        expect(find.byType(Image), findsNWidgets(expectedSprites));
      });
    }
  });

  testWidgets('keeps the artwork proportions', (tester) async {
    await tester.pumpWidget(testHarness(const AppLoadingAnimation(size: 300)));

    final box = tester.getSize(find.byType(AppLoadingAnimation));

    expect(box.width, 300);
    // The illustration is 1536x1024, so the scene is 3:2.
    expect(box.height, closeTo(200, 0.01));
  });

  testWidgets('is announced to a screen reader', (tester) async {
    final handle = tester.ensureSemantics();

    await tester.pumpWidget(testHarness(const AppLoadingAnimation()));

    final l10n = await loadLocalizations(allLocales.first);

    expect(
      tester.getSemantics(find.byType(AppLoadingAnimation)).label,
      contains(l10n.actionLoading),
    );

    handle.dispose();
  });

  testWidgets('the medicines actually move', (tester) async {
    await tester.pumpWidget(testHarness(const AppLoadingAnimation()));

    Rect firstMedicine() => tester.getRect(find.byType(Image).first);

    final atStart = firstMedicine();
    await tester.pump(const Duration(milliseconds: 600));
    final later = firstMedicine();

    expect(later, isNot(atStart));

    // Left running, the controller would never settle, so the test ends the
    // loop rather than leaving a timer pending.
    await tester.pumpWidget(testHarness(const SizedBox.shrink()));
  });

  testWidgets('holds still when the system asks for no motion', (tester) async {
    // A pharmacist who has turned motion off must not be shown a loop; the
    // art still reads as "loading" standing still.
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: testHarness(const AppLoadingAnimation()),
      ),
    );

    final atStart = tester.getRect(find.byType(Image).first);
    await tester.pump(const Duration(milliseconds: 900));

    expect(tester.getRect(find.byType(Image).first), atStart);
  });
}
