import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Builds the light and dark themes of the application.
///
/// Component level theming is intentionally absent until the UI design is
/// approved; both schemes derive from one seed so the two stay in step.
abstract final class AppTheme {
  static ThemeData get light => _build(Brightness.light);

  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.seed,
      brightness: brightness,
      error: AppColors.error,
    );

    return ThemeData(
      colorScheme: colorScheme,
      visualDensity: VisualDensity.adaptivePlatformDensity,
    );
  }
}
