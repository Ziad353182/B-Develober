import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacist_app/core/error/failure.dart';
import 'package:pharmacist_app/core/presentation/widgets/widgets.dart';
import 'package:pharmacist_app/core/theme/tokens/tokens.dart';

import '../../support/test_harness.dart';

void main() {
  for (final locale in allLocales) {
    group('in ${locale.languageCode}', () {
      testWidgets('empty shows no retry, because nothing failed', (
        tester,
      ) async {
        final l10n = await loadLocalizations(locale);

        await tester.pumpWidget(
          testHarness(
            AppMessageState.empty(title: l10n.stateEmptyTitle),
            locale: locale,
          ),
        );

        expect(find.text(l10n.stateEmptyTitle), findsOneWidget);
        expect(findAppIcon(AppIcons.empty), findsOneWidget);
        expect(find.byType(AppButton), findsNothing);
      });

      testWidgets('error shows the title, the message and a retry', (
        tester,
      ) async {
        final l10n = await loadLocalizations(locale);

        await tester.pumpWidget(
          testHarness(
            AppMessageState.error(
              title: l10n.stateErrorTitle,
              message: l10n.errorServer,
              actionLabel: l10n.actionRetry,
              onActionPressed: () {},
            ),
            locale: locale,
          ),
        );

        expect(find.text(l10n.stateErrorTitle), findsOneWidget);
        expect(find.text(l10n.errorServer), findsOneWidget);
        expect(find.text(l10n.actionRetry), findsOneWidget);
        expect(findAppIcon(AppIcons.error), findsOneWidget);
      });

      testWidgets('offline uses its own glyph', (tester) async {
        final l10n = await loadLocalizations(locale);

        await tester.pumpWidget(
          testHarness(
            AppMessageState.offline(title: l10n.stateOfflineTitle),
            locale: locale,
          ),
        );

        expect(findAppIcon(AppIcons.offline), findsOneWidget);
        expect(findAppIcon(AppIcons.error), findsNothing);
      });
    });
  }

  testWidgets('the action calls back', (tester) async {
    var taps = 0;

    await tester.pumpWidget(
      testHarness(
        AppMessageState.error(
          title: 'Failed',
          actionLabel: 'Retry',
          onActionPressed: () => taps++,
        ),
      ),
    );

    await tester.tap(find.text('Retry'));
    await tester.pump();

    expect(taps, 1);
  });

  testWidgets('an action label with no callback shows no button', (
    tester,
  ) async {
    // A button that does nothing teaches the user not to trust buttons.
    await tester.pumpWidget(
      testHarness(
        const AppMessageState.error(title: 'Failed', actionLabel: 'Retry'),
      ),
    );

    expect(find.byType(AppButton), findsNothing);
  });

  group('forFailure', () {
    testWidgets('picks offline for a network failure', (tester) async {
      final l10n = await loadLocalizations(const Locale('ar'));

      await tester.pumpWidget(
        testHarness(
          Builder(
            builder: (context) => AppMessageState.forFailure(
              failure: const Failure.network(),
              context: context,
              onRetry: () {},
            ),
          ),
        ),
      );

      expect(find.text(l10n.stateOfflineTitle), findsOneWidget);
    });

    testWidgets('picks error for anything else', (tester) async {
      final l10n = await loadLocalizations(const Locale('ar'));

      await tester.pumpWidget(
        testHarness(
          Builder(
            builder: (context) => AppMessageState.forFailure(
              failure: const Failure.forbidden(),
              context: context,
            ),
          ),
        ),
      );

      expect(find.text(l10n.stateErrorTitle), findsOneWidget);
      expect(find.text(l10n.errorForbidden), findsOneWidget);
    });
  });
}
