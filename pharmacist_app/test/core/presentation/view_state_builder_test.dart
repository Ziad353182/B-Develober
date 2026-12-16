import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacist_app/core/error/failure.dart';
import 'package:pharmacist_app/core/presentation/state/view_state.dart';
import 'package:pharmacist_app/core/presentation/widgets/widgets.dart';
import 'package:pharmacist_app/core/theme/tokens/tokens.dart';

import '../../support/test_harness.dart';

void main() {
  Widget builderFor(
    ViewState<List<String>> state, {
    Locale locale = const Locale('ar'),
    VoidCallback? onRetry,
  }) => testHarness(
    ViewStateBuilder<List<String>>(
      state: state,
      onRetry: onRetry,
      onSuccess: (context, data) => Text(data.join(', ')),
    ),
    locale: locale,
  );

  for (final locale in allLocales) {
    group('in ${locale.languageCode}', () {
      testWidgets('initial renders nothing', (tester) async {
        await tester.pumpWidget(
          builderFor(const ViewState<List<String>>.initial(), locale: locale),
        );

        expect(find.byType(AppSkeleton), findsNothing);
        expect(find.byType(AppMessageState), findsNothing);
      });

      testWidgets('loading renders the skeleton', (tester) async {
        await tester.pumpWidget(
          builderFor(const ViewState<List<String>>.loading(), locale: locale),
        );

        expect(find.byType(AppSkeleton), findsOneWidget);
        expect(find.byType(AppListTile), findsWidgets);
      });

      testWidgets('success renders the content', (tester) async {
        await tester.pumpWidget(
          builderFor(
            const ViewState<List<String>>.success(<String>['أ', 'ب']),
            locale: locale,
          ),
        );

        expect(find.text('أ, ب'), findsOneWidget);
      });

      testWidgets('empty renders the empty state, not the error one', (
        tester,
      ) async {
        final l10n = await loadLocalizations(locale);

        await tester.pumpWidget(
          builderFor(const ViewState<List<String>>.empty(), locale: locale),
        );

        expect(find.text(l10n.stateEmptyTitle), findsOneWidget);
        expect(findAppIcon(AppIcons.empty), findsOneWidget);
        // An empty list is not a failure: no retry button.
        expect(find.text(l10n.actionRetry), findsNothing);
      });

      testWidgets('a network failure renders the OFFLINE state', (
        tester,
      ) async {
        // "Check your connection" tells the pharmacist what to do;
        // "something went wrong" sends them to support.
        final l10n = await loadLocalizations(locale);

        await tester.pumpWidget(
          builderFor(
            const ViewState<List<String>>.failure(Failure.network()),
            locale: locale,
            onRetry: () {},
          ),
        );

        expect(find.text(l10n.stateOfflineTitle), findsOneWidget);
        expect(find.text(l10n.stateErrorTitle), findsNothing);
        expect(findAppIcon(AppIcons.offline), findsOneWidget);
      });

      testWidgets('a server failure renders the generic error state', (
        tester,
      ) async {
        final l10n = await loadLocalizations(locale);

        await tester.pumpWidget(
          builderFor(
            const ViewState<List<String>>.failure(
              Failure.server(statusCode: 500),
            ),
            locale: locale,
            onRetry: () {},
          ),
        );

        expect(find.text(l10n.stateErrorTitle), findsOneWidget);
        expect(findAppIcon(AppIcons.error), findsOneWidget);
      });
    });
  }

  testWidgets('the failure state shows the backend message', (tester) async {
    await tester.pumpWidget(
      builderFor(
        const ViewState<List<String>>.failure(
          Failure.server(serverMessage: 'المخزن لا يملك هذا الصنف'),
        ),
      ),
    );

    expect(find.text('المخزن لا يملك هذا الصنف'), findsOneWidget);
  });

  testWidgets('retry is offered only for a retryable failure', (tester) async {
    final l10n = await loadLocalizations(const Locale('ar'));
    var retries = 0;

    await tester.pumpWidget(
      builderFor(
        const ViewState<List<String>>.failure(Failure.network()),
        onRetry: () => retries++,
      ),
    );

    await tester.tap(find.text(l10n.actionRetry));
    await tester.pump();

    expect(retries, 1);

    await tester.pumpWidget(
      builderFor(
        const ViewState<List<String>>.failure(Failure.forbidden()),
        onRetry: () => retries++,
      ),
    );

    // A forbidden action will not become allowed on a second attempt.
    expect(find.text(l10n.actionRetry), findsNothing);
  });

  testWidgets('without onRetry no button is shown', (tester) async {
    final l10n = await loadLocalizations(const Locale('ar'));

    await tester.pumpWidget(
      builderFor(const ViewState<List<String>>.failure(Failure.network())),
    );

    expect(find.text(l10n.actionRetry), findsNothing);
  });

  testWidgets('a screen can override any case', (tester) async {
    await tester.pumpWidget(
      testHarness(
        ViewStateBuilder<List<String>>(
          state: const ViewState<List<String>>.empty(),
          onSuccess: (context, data) => const SizedBox.shrink(),
          onEmpty: (context) => const Text('لا توجد طلبات بعد'),
        ),
      ),
    );

    expect(find.text('لا توجد طلبات بعد'), findsOneWidget);
    expect(find.byType(AppMessageState), findsNothing);
  });

  testWidgets('a custom empty title is used', (tester) async {
    await tester.pumpWidget(
      testHarness(
        ViewStateBuilder<List<String>>(
          state: const ViewState<List<String>>.empty(),
          emptyTitle: 'لا توجد طلبات بعد',
          onSuccess: (context, data) => const SizedBox.shrink(),
        ),
      ),
    );

    expect(find.text('لا توجد طلبات بعد'), findsOneWidget);
  });
}
