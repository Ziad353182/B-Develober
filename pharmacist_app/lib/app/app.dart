// `material_ui` now ships its own `GlobalMaterialLocalizations`, so the one
// in `flutter_localizations` is hidden to keep the reference unambiguous.
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/localization/app_localization_config.dart';
import '../core/theme/app_theme.dart';
import '../l10n/generated/app_localizations.dart';
import 'router/app_router.dart';

/// Root widget of the application.
///
/// It owns nothing but configuration: localisation, theming and the router.
/// Arabic and right to left layout come from the locale, so no screen has to
/// handle text direction itself.
class PharmacistApp extends StatefulWidget {
  const PharmacistApp({super.key});

  @override
  State<PharmacistApp> createState() => _PharmacistAppState();
}

class _PharmacistAppState extends State<PharmacistApp> {
  /// Built once: rebuilding the router would reset the navigation stack.
  late final GoRouter _router = AppRouter.create();

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    routerConfig: _router,
    localizationsDelegates: const <LocalizationsDelegate<Object>>[
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
    ],
    supportedLocales: AppLocalizationConfig.supportedLocales,
    localeResolutionCallback: AppLocalizationConfig.resolve,
  );
}
