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
import 'package:pharmacist_app/features/auth/auth_module.dart';
import 'package:pharmacist_app/features/warehouse/warehouse_module.dart';
import 'package:pharmacist_app/l10n/generated/app_localizations.dart';

import '../../support/test_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late GoRouter router;

  setUp(() async {
    await resetDependencies();
    serviceLocator.registerSingleton<FailureMapper>(const FailureMapper());
    registerAuthModuleDependencies();
    registerAuthModule();
    registerWarehouseModule();
    router = AppRouter.create(logger: const ConsoleAppLogger(isVerbose: false));
    addTearDown(router.dispose);
  });

  tearDown(() async {
    await resetDependencies();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 2400);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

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
  }

  Finder backTile() => find.descendant(
    of: find.byType(AppIconButton),
    matching: find.byType(Container),
  );

  String currentPath() => router.routerDelegate.currentConfiguration.uri.path;

  testWidgets('cold open shows the back button and it lands on home', (
    tester,
  ) async {
    await pumpApp(tester);

    // A deep link with nothing underneath: warehouse details is the root.
    router.go(AppRoutes.warehouseDetailsPath('wh-001'));
    await tester.pumpAndSettle();

    expect(backTile(), findsOneWidget);

    await tester.tap(backTile().first);
    await tester.pumpAndSettle();

    expect(currentPath(), AppRoutes.homePath);
    expect(find.byType(AppBottomNavigationBar), findsOneWidget);
  });

  testWidgets('system back on a cold open also lands on home', (tester) async {
    await pumpApp(tester);

    router.go(AppRoutes.warehouseDetailsPath('wh-001'));
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(currentPath(), AppRoutes.homePath);
  });

  testWidgets('pushed flow is unchanged: back pops to the previous page', (
    tester,
  ) async {
    await pumpApp(tester);

    router.go(AppRoutes.homePath);
    await tester.pumpAndSettle();
    unawaited(router.push(AppRoutes.warehouseDetailsPath('wh-001')));
    await tester.pumpAndSettle();

    expect(backTile(), findsOneWidget);

    await tester.tap(backTile().first);
    await tester.pumpAndSettle();

    expect(currentPath(), AppRoutes.homePath);
    expect(backTile(), findsNothing);
  });
}
