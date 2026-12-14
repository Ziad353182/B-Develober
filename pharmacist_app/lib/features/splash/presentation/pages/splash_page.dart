import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/tokens/tokens.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// First screen of the application.
///
/// It exists so the project is runnable; it holds no business logic and is
/// replaced once the authentication flow decides where to send the user.
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final config = AppConfig.fromEnvironment();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  localizations.appTitle,
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                if (!config.isProduction) ...<Widget>[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    config.environment,
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
