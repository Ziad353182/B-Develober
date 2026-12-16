import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacist_app/core/localization/app_localization_config.dart';
import 'package:pharmacist_app/core/presentation/widgets/app_skeleton.dart';
import 'package:pharmacist_app/core/theme/app_theme.dart';
import 'package:pharmacist_app/core/theme/tokens/tokens.dart';
import 'package:pharmacist_app/l10n/generated/app_localizations.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../support/test_harness.dart';

/// The skeletonizer finder: [Skeletonizer] is a factory whose instances are a
/// private implementation class, so an exact-type finder cannot see them.
Finder _skeletonizer() =>
    find.byWidgetPredicate((widget) => widget is Skeletonizer);

void main() {
  testWidgets('skeletonizes the child with the shimmer tokens', (tester) async {
    await tester.pumpWidget(
      testHarness(
        const AppSkeleton(child: SizedBox(height: 24, child: Text('محتوى'))),
      ),
    );
    await tester.pump();

    expect(find.byType(AppSkeleton), findsOneWidget);
    expect(_skeletonizer(), findsOneWidget);

    final skeletonizer = tester.widget<Skeletonizer>(_skeletonizer());
    expect(skeletonizer.enabled, isTrue);
    expect(skeletonizer.ignorePointers, isTrue);

    final effect = skeletonizer.effect;
    expect(effect, isA<ShimmerEffect>());
    final shimmer = effect as ShimmerEffect;
    expect(shimmer.colors, <Color>[
      AppColors.shimmerBase,
      AppColors.shimmerHighlight,
      AppColors.shimmerBase,
    ]);
    expect(shimmer.duration, AppDurations.shimmer);
  });

  testWidgets('announces loading once and hides the child from semantics', (
    tester,
  ) async {
    final l10n = await loadLocalizations(AppLocalizationConfig.arabic);
    await tester.pumpWidget(
      testHarness(
        const AppSkeleton(child: SizedBox(height: 24, child: Text('محتوى'))),
      ),
    );
    await tester.pump();

    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.label == l10n.actionLoading &&
            widget.properties.liveRegion == true,
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(AppSkeleton),
        matching: find.byType(ExcludeSemantics),
      ),
      findsWidgets,
    );

    final semantics = tester.ensureSemantics();
    expect(find.bySemanticsLabel(l10n.actionLoading), findsOneWidget);
    expect(find.bySemanticsLabel('محتوى'), findsNothing);
    semantics.dispose();
  });

  testWidgets('reduced motion paints the static base colour', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: AppLocalizationConfig.arabic,
        theme: AppTheme.light,
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizationConfig.supportedLocales,
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: const Scaffold(
              body: AppSkeleton(
                child: SizedBox(height: 24, child: Text('محتوى')),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final effect = tester.widget<Skeletonizer>(_skeletonizer()).effect;
    expect(effect, isA<SolidColorEffect>());
    expect((effect as SolidColorEffect).color, AppColors.shimmerBase);
    expect(effect.duration, Duration.zero);
  });

  testWidgets('the sweep follows the reading direction', (tester) async {
    Future<ShimmerEffect> pumpIn(Locale locale) async {
      await tester.pumpWidget(
        testHarness(
          const AppSkeleton(child: SizedBox(height: 24, child: Text('x'))),
          locale: locale,
          freshApp: true,
        ),
      );
      await tester.pump();
      return tester.widget<Skeletonizer>(_skeletonizer()).effect
          as ShimmerEffect;
    }

    final arabic = await pumpIn(AppLocalizationConfig.arabic);
    expect(
      arabic.begin.resolve(TextDirection.rtl).x,
      greaterThan(arabic.end.resolve(TextDirection.rtl).x),
    );

    final english = await pumpIn(const Locale('en'));
    expect(
      english.begin.resolve(TextDirection.ltr).x,
      lessThan(english.end.resolve(TextDirection.ltr).x),
    );
  });
}
