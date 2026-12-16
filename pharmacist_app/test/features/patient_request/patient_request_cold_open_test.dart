import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmacist_app/app/di/service_locator.dart';
import 'package:pharmacist_app/app/router/app_router.dart';
import 'package:pharmacist_app/app/router/app_routes.dart';
import 'package:pharmacist_app/core/localization/app_localization_config.dart';
import 'package:pharmacist_app/core/logging/app_logger.dart';
import 'package:pharmacist_app/core/presentation/widgets/widgets.dart';
import 'package:pharmacist_app/core/theme/app_theme.dart';
import 'package:pharmacist_app/features/patient_request/data/mock_patient_request_repository.dart';
import 'package:pharmacist_app/features/patient_request/domain/patient_request_repository.dart';
import 'package:pharmacist_app/features/patient_request/patient_request_module.dart';
import 'package:pharmacist_app/features/patient_request/presentation/cubits/patient_request_list/patient_request_list_cubit.dart';
import 'package:pharmacist_app/l10n/generated/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late GoRouter router;

  setUp(() async {
    await resetDependencies();
    registerPatientRequestModule();
    // The module ticks on the device clock every second; pin the seeded
    // clock so pumpAndSettle can settle on the list.
    await serviceLocator.unregister<PatientRequestListCubit>();
    serviceLocator.registerFactory<PatientRequestListCubit>(
      () => PatientRequestListCubit(
        serviceLocator<PatientRequestRepository>(),
        clock: () => MockPatientRequestRepository.seededNow,
        tickInterval: const Duration(hours: 1),
      ),
    );
    router = AppRouter.create(logger: const ConsoleAppLogger(isVerbose: false));
    addTearDown(router.dispose);
  });

  tearDown(() async {
    await resetDependencies();
  });

  Future<void> pumpApp(WidgetTester tester, String location) async {
    // The router starts on the sign-in screen; move it before the first
    // frame so the test opens the deep link without the auth graph registered.
    router.go(location);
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

  testWidgets('cold open details shows back and it lands on the list', (
    tester,
  ) async {
    await pumpApp(tester, AppRoutes.requestDetailsPath('req-001'));

    expect(backTile(), findsOneWidget);

    await tester.tap(backTile().first);
    await tester.pumpAndSettle();

    expect(currentPath(), AppRoutes.requestsPath);
    expect(find.byType(AppBottomNavigationBar), findsOneWidget);
  });

  testWidgets('system back on a cold details open also lands on the list', (
    tester,
  ) async {
    await pumpApp(tester, AppRoutes.requestDetailsPath('req-001'));

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(currentPath(), AppRoutes.requestsPath);
  });

  testWidgets('cold open chosen order shows back and it lands on details', (
    tester,
  ) async {
    await pumpApp(tester, AppRoutes.chosenOrderPath('req-001'));

    // The chat action is the second icon button; the header back is first.
    expect(find.byType(AppIconButton), findsNWidgets(2));

    await tester.tap(find.byType(AppIconButton).first);
    await tester.pumpAndSettle();

    expect(currentPath(), AppRoutes.requestDetailsPath('req-001'));
  });

  testWidgets('system back on a cold chosen open also lands on details', (
    tester,
  ) async {
    await pumpApp(tester, AppRoutes.chosenOrderPath('req-001'));

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(currentPath(), AppRoutes.requestDetailsPath('req-001'));
  });

  testWidgets('pushed flow is unchanged: back pops to the list', (
    tester,
  ) async {
    await pumpApp(tester, AppRoutes.requestsPath);

    unawaited(router.push(AppRoutes.requestDetailsPath('req-001')));
    await tester.pumpAndSettle();

    expect(backTile(), findsOneWidget);

    await tester.tap(backTile().first);
    await tester.pumpAndSettle();

    expect(currentPath(), AppRoutes.requestsPath);
    expect(backTile(), findsNothing);
  });
}
