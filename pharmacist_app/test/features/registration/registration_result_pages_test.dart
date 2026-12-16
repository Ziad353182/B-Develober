import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacist_app/core/presentation/widgets/widgets.dart';
import 'package:pharmacist_app/features/registration/presentation/pages/registration_rejected_page.dart';
import 'package:pharmacist_app/features/registration/presentation/pages/registration_under_review_page.dart';
import 'package:pharmacist_app/features/registration/presentation/widgets/administration_note.dart';

import '../../support/test_harness.dart';

void main() {
  /// The design's frame, so the result column is laid out as drawn.
  void useDesignSurface(WidgetTester tester) {
    tester.view
      ..physicalSize = const Size(375 * 3, 823 * 3)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  /// The entrance animation runs for `AppDurations.slow`; pumping past it
  /// leaves both screens at rest. `pumpAndSettle` is not used: the artwork is
  /// an animated GIF, so the frame scheduler never goes quiet.
  Future<void> settleEntrance(WidgetTester tester) =>
      tester.pump(const Duration(milliseconds: 600));

  for (final locale in allLocales) {
    group('in ${locale.languageCode}', () {
      testWidgets('the under-review screen says what is happening and offers '
          'nothing to do', (tester) async {
        final l10n = await loadLocalizations(locale);
        useDesignSurface(tester);

        await tester.pumpWidget(
          testHarness(const RegistrationUnderReviewPage(), locale: locale),
        );
        await settleEntrance(tester);

        expect(find.text(l10n.registrationUnderReviewTitle), findsOneWidget);
        expect(find.text(l10n.registrationUnderReviewMessage), findsOneWidget);
        expect(find.text(l10n.registrationUnderReviewPill), findsOneWidget);

        // Terminal: there is nothing the pharmacist can press.
        expect(find.byType(AppButton), findsNothing);
        expect(find.byType(BackButton), findsNothing);
      });

      testWidgets('the rejected screen shows the reviewer note and returns to '
          'the form', (tester) async {
        final l10n = await loadLocalizations(locale);
        useDesignSurface(tester);
        var edited = false;

        await tester.pumpWidget(
          testHarness(
            RegistrationRejectedPage(
              administrationNote: 'صورة الترخيص غير واضحة.',
              onEditDetails: () => edited = true,
            ),
            locale: locale,
          ),
        );
        await settleEntrance(tester);

        expect(find.text(l10n.registrationRejectedTitle), findsOneWidget);
        expect(find.text(l10n.registrationRejectedPill), findsOneWidget);
        expect(find.text(l10n.registrationAdminNotesTitle), findsOneWidget);
        expect(find.text('صورة الترخيص غير واضحة.'), findsOneWidget);

        await tester.tap(find.text(l10n.registrationEditDetails));
        await tester.pump();

        expect(edited, isTrue);
      });

      testWidgets('a rejection with no note draws no empty block', (
        tester,
      ) async {
        final l10n = await loadLocalizations(locale);
        useDesignSurface(tester);

        await tester.pumpWidget(
          testHarness(
            RegistrationRejectedPage(
              administrationNote: null,
              onEditDetails: () {},
            ),
            locale: locale,
          ),
        );
        await settleEntrance(tester);

        expect(find.byType(AdministrationNote), findsNothing);
        expect(find.text(l10n.registrationAdminNotesTitle), findsNothing);
        // The screen still works: the way back is still there.
        expect(find.text(l10n.registrationEditDetails), findsOneWidget);
      });
    });
  }

  testWidgets('a long reviewer note scrolls rather than overflowing', (
    tester,
  ) async {
    useDesignSurface(tester);

    await tester.pumpWidget(
      testHarness(
        RegistrationRejectedPage(
          administrationNote: List<String>.filled(
            40,
            'صورة الترخيص غير واضحة.',
          ).join(' '),
          onEditDetails: () {},
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));

    expect(tester.takeException(), isNull);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });
}
