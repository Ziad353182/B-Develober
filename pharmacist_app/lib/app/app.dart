import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/localization/app_localization_config.dart';
import '../core/localization/locale_controller.dart';
import '../core/logging/app_logger.dart';
import '../core/network/network_status.dart';
import '../core/presentation/widgets/offline_toast_listener.dart';
import '../core/theme/app_theme.dart';
import '../l10n/generated/app_localizations.dart';
import 'di/service_locator.dart';
import 'router/app_router.dart';

/// Root widget of the application.
///
/// It owns nothing but configuration: localisation, theming and the router.
/// Arabic and right-to-left layout come from the locale, so no screen has to
/// handle text direction itself.
///
/// The locale is driven by [LocaleController] rather than by the device alone,
/// so the in-app language switch takes effect immediately and the
/// `Accept-Language` header the networking layer sends is read from the same
/// source — the interface and the server's messages cannot end up in different
/// languages.
class PharmacistApp extends StatelessWidget {
  const PharmacistApp({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<LocaleController>.value(
    value: serviceLocator<LocaleController>(),
    child: const _PharmacistAppView(),
  );
}

class _PharmacistAppView extends StatefulWidget {
  const _PharmacistAppView();

  @override
  State<_PharmacistAppView> createState() => _PharmacistAppViewState();
}

class _PharmacistAppViewState extends State<_PharmacistAppView> {
  /// Built once: rebuilding the router would reset the navigation stack, which
  /// a language switch must not do.
  late final GoRouter _router = AppRouter.create(
    logger: serviceLocator<AppLogger>(),
  );

  @override
  Widget build(BuildContext context) => BlocBuilder<LocaleController, Locale>(
    builder: (context, locale) => MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      routerConfig: _router,
      // Below the MaterialApp-owned ScaffoldMessenger, so the offline toast
      // can be shown over every route from this one listener.
      builder: (context, child) => OfflineToastListener(
        networkStatus: serviceLocator<NetworkStatus>(),
        child: child ?? const SizedBox.shrink(),
      ),
      locale: locale,
      // `GlobalMaterialLocalizations.delegates` — plural — is used instead
      // of listing the delegates one by one. It carries the Cupertino
      // delegate as well, which the app needs because Material widgets fall
      // back to Cupertino behaviour on iOS: without it, an Arabic locale
      // throws "a CupertinoLocalizations delegate that supports the ar
      // locale was not found" on the first frame.
      //
      // It comes from `material_ui`, which ships its own copies of the
      // Global* classes; `flutter_localizations` is not imported here at
      // all, so there is nothing to hide and no ambiguity to resolve.
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizationConfig.supportedLocales,
      localeResolutionCallback: AppLocalizationConfig.resolve,
    ),
  );
}
