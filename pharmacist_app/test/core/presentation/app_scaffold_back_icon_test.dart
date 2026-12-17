import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacist_app/core/localization/app_localization_config.dart';
import 'package:pharmacist_app/core/presentation/widgets/widgets.dart';
import 'package:pharmacist_app/core/theme/tokens/tokens.dart';

import '../../support/test_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpHeader(
    WidgetTester tester,
    double width, {
    required Locale locale,
    required String title,
    AppIconData? backIcon,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 700);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      testHarness(
        Navigator(
          initialRoute: '/',
          onGenerateInitialRoutes: (state, name) => <Route<dynamic>>[
            MaterialPageRoute<void>(builder: (_) => const Text('root')),
            MaterialPageRoute<void>(
              builder: (_) => backIcon == null
                  ? AppScaffold(title: title, body: const Text('b'))
                  : AppScaffold(
                      title: title,
                      backIcon: backIcon,
                      body: const Text('b'),
                    ),
            ),
          ],
        ),
        locale: locale,
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder tile() => find.descendant(
    of: find.byType(AppIconButton),
    matching: find.byType(Container),
  );

  for (final width in <double>[375, 360]) {
    for (final (locale, title, rtl) in <(Locale, String, bool)>[
      (AppLocalizationConfig.arabic, 'عنوان', true),
      (const Locale('en'), 'Title', false),
    ]) {
      testWidgets('back arrow is 24 in the 38 tile at width $width '
          '(${rtl ? 'RTL' : 'LTR'})', (tester) async {
        await pumpHeader(tester, width, locale: locale, title: title);

        expect(findAppIcon(AppIcons.backArrow), findsOneWidget);
        // The exported stem arrow is 18 wide and 15 tall in its 24 box, so
        // the box is 24 and the glyph stays at the design size. The tile is
        // 38 by owner visual choice; the reference measured 44.
        expect(tester.getSize(find.byType(AppIcon).first), const Size(24, 24));
        expect(tester.getSize(tile()), const Size(38, 38));
        expect(tester.getSize(find.byType(AppIconButton)).height, 48);

        final tileRect = tester.getRect(tile());
        final titleRect = tester.getRect(find.text(title));
        if (rtl) {
          expect(tileRect.center.dx, greaterThan(titleRect.center.dx));
        } else {
          expect(tileRect.center.dx, lessThan(titleRect.center.dx));
        }
      });
    }
  }

  testWidgets('a screen can request the chevron back glyph', (tester) async {
    await pumpHeader(
      tester,
      375,
      locale: AppLocalizationConfig.arabic,
      title: 'عنوان',
      backIcon: AppIcons.back,
    );

    expect(findAppIcon(AppIcons.back), findsOneWidget);
    expect(findAppIcon(AppIcons.backArrow), findsNothing);
  });
}
