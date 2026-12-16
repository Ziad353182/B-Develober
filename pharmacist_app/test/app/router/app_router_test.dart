import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacist_app/app/di/service_locator.dart';
import 'package:pharmacist_app/app/router/app_router.dart';
import 'package:pharmacist_app/app/router/app_routes.dart';
import 'package:pharmacist_app/core/error/failure_mapper.dart';
import 'package:pharmacist_app/core/localization/app_localization_config.dart';
import 'package:pharmacist_app/core/logging/app_logger.dart';
import 'package:pharmacist_app/core/presentation/widgets/widgets.dart';
import 'package:pharmacist_app/core/theme/app_theme.dart';
import 'package:pharmacist_app/core/theme/tokens/tokens.dart';
import 'package:pharmacist_app/features/auth/auth_module.dart';
import 'package:pharmacist_app/features/patient_request/patient_request_module.dart';
import 'package:pharmacist_app/features/patient_request/presentation/pages/patient_request_list_page.dart';
import 'package:pharmacist_app/features/warehouse/presentation/pages/credit_request_page.dart';
import 'package:pharmacist_app/features/warehouse/presentation/pages/warehouse_details_page.dart';
import 'package:pharmacist_app/features/warehouse/warehouse_module.dart';
import 'package:pharmacist_app/l10n/generated/app_localizations.dart';

import '../../support/test_harness.dart';

void main() {
  void registerRouterModules() {
    serviceLocator.registerSingleton<FailureMapper>(const FailureMapper());
    registerAuthModuleDependencies();
    registerAuthModule();
    registerPatientRequestModule();
    registerWarehouseModule();
  }

  setUp(() async {
    await resetDependencies();
    registerRouterModules();
  });

  tearDown(() async {
    await resetDependencies();
  });

  group('shell routing', () {
    testWidgets('shows no bar on the splash and the bar on a branch', (
      tester,
    ) async {
      final router = AppRouter.create(
        logger: const ConsoleAppLogger(isVerbose: false),
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.light,
          routerConfig: router,
          locale: AppLocalizationConfig.arabic,
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizationConfig.supportedLocales,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppBottomNavigationBar), findsNothing);

      router.go(AppRoutes.requestsPath);
      await tester.pumpAndSettle();

      expect(find.byType(AppBottomNavigationBar), findsOneWidget);
      final selected = tester.widget<Text>(
        find.descendant(
          of: find.byType(AppBottomNavigationBar),
          matching: find.text('طلب روشتة'),
        ),
      );
      expect(selected.style?.fontWeight, AppFontWeight.semiBold);
    });

    testWidgets('tapping a destination switches the branch', (tester) async {
      final router = AppRouter.create(
        logger: const ConsoleAppLogger(isVerbose: false),
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.light,
          routerConfig: router,
          locale: AppLocalizationConfig.arabic,
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizationConfig.supportedLocales,
        ),
      );
      await tester.pumpAndSettle();

      router.go(AppRoutes.homePath);
      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(
          of: find.byType(AppBottomNavigationBar),
          matching: find.text('السلة'),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        AppRoutes.cartPath,
      );
      final selected = tester.widget<Text>(
        find.descendant(
          of: find.byType(AppBottomNavigationBar),
          matching: find.text('السلة'),
        ),
      );
      expect(selected.style?.fontWeight, AppFontWeight.semiBold);
    });

    testWidgets('switching branches preserves place, re-tap returns to root', (
      tester,
    ) async {
      final router = AppRouter.create(
        logger: const ConsoleAppLogger(isVerbose: false),
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.light,
          routerConfig: router,
          locale: AppLocalizationConfig.arabic,
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizationConfig.supportedLocales,
        ),
      );
      await tester.pumpAndSettle();

      router.go(AppRoutes.requestsPath);
      await tester.pumpAndSettle();

      // Every branch here declares only its root route, so branch depth is
      // the place a reset would throw away: push one more copy of the
      // branch root onto the branch stack, then switch away and back.
      int requestsPages() => tester
          .widgetList(find.byType(PatientRequestListPage, skipOffstage: false))
          .length;

      expect(requestsPages(), 1);
      // The push future completes only when the pushed page is popped, so
      // it is deliberately not awaited here.
      unawaited(router.push(AppRoutes.requestsPath));
      await tester.pumpAndSettle();
      expect(requestsPages(), 2);

      await tester.tap(
        find.descendant(
          of: find.byType(AppBottomNavigationBar),
          matching: find.text('السلة'),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        AppRoutes.cartPath,
      );

      await tester.tap(
        find.descendant(
          of: find.byType(AppBottomNavigationBar),
          matching: find.text('طلب روشتة'),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        AppRoutes.requestsPath,
      );
      expect(requestsPages(), 2);

      await tester.tap(
        find.descendant(
          of: find.byType(AppBottomNavigationBar),
          matching: find.text('طلب روشتة'),
        ),
      );
      await tester.pumpAndSettle();
      expect(requestsPages(), 1);
    });
  });

  group('credit request back', () {
    Future<GoRouter> pumpRouter(WidgetTester tester, String location) async {
      await resetDependencies();
      registerRouterModules();
      final router = AppRouter.create(
        logger: const ConsoleAppLogger(isVerbose: false),
      );
      addTearDown(router.dispose);
      addTearDown(resetDependencies);

      await tester.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.light,
          routerConfig: router,
          locale: AppLocalizationConfig.arabic,
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizationConfig.supportedLocales,
        ),
      );
      await tester.pumpAndSettle();

      router.go(location);
      await tester.pumpAndSettle();
      return router;
    }

    Future<void> tapVisibleText(WidgetTester tester, String text) async {
      final button = find.ancestor(
        of: find.text(text),
        matching: find.byType(AppButton),
      );
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    testWidgets('back with nothing to pop lands on warehouse details', (
      tester,
    ) async {
      final router = await pumpRouter(
        tester,
        AppRoutes.creditRequestPath('wh-001'),
      );

      await tapVisibleText(tester, 'رجوع للدفع');

      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        AppRoutes.warehouseDetailsPath('wh-001'),
      );
    });

    testWidgets(
      'system back on a deep-linked form lands on warehouse details',
      (tester) async {
        final router = await pumpRouter(
          tester,
          AppRoutes.creditRequestPath('wh-001'),
        );

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();

        expect(
          router.routerDelegate.currentConfiguration.uri.path,
          AppRoutes.warehouseDetailsPath('wh-001'),
        );
        expect(find.byType(WarehouseDetailsPage), findsOneWidget);
      },
    );

    testWidgets(
      'the header back button on a deep-linked form lands on warehouse',
      (tester) async {
        final router = await pumpRouter(
          tester,
          AppRoutes.creditRequestPath('wh-001'),
        );

        final backButton = find.byType(AppIconButton);
        expect(backButton, findsOneWidget);

        await tester.tap(backButton);
        await tester.pumpAndSettle();

        expect(
          router.routerDelegate.currentConfiguration.uri.path,
          AppRoutes.warehouseDetailsPath('wh-001'),
        );
        expect(find.byType(WarehouseDetailsPage), findsOneWidget);
      },
    );

    testWidgets('back in the pushed flow returns to warehouse details', (
      tester,
    ) async {
      await pumpRouter(tester, AppRoutes.warehouseDetailsPath('wh-001'));

      await tapVisibleText(tester, 'طلب تفعيل الآجل');
      expect(find.byType(CreditRequestPage), findsOneWidget);

      await tapVisibleText(tester, 'رجوع للدفع');

      expect(find.byType(CreditRequestPage), findsNothing);
      expect(find.byType(WarehouseDetailsPage), findsOneWidget);
    });

    testWidgets('a sent request refreshes the credit status on return', (
      tester,
    ) async {
      await pumpRouter(tester, AppRoutes.warehouseDetailsPath('wh-001'));
      expect(find.text('غير مفعّل لصيدليتك'), findsOneWidget);

      await tapVisibleText(tester, 'طلب تفعيل الآجل');
      await tapVisibleText(tester, 'إرسال طلب التفعيل');
      expect(find.text('تم إرسال طلب الشراء الآجل'), findsOneWidget);

      await tapVisibleText(tester, 'العودة للدفع');

      expect(find.byType(WarehouseDetailsPage), findsOneWidget);
      expect(find.text('الآجل قيد المراجعة'), findsOneWidget);
      expect(find.text('غير مفعّل لصيدليتك'), findsNothing);
    });
  });
}
