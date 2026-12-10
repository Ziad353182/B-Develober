import 'package:material_ui/material_ui.dart';

/// Brand palette seeds.
///
/// Only the seeds live here; the full tonal palettes are derived by
/// [ColorScheme.fromSeed] so light and dark stay consistent. Replace the
/// values once the visual identity of the platform is supplied.
abstract final class AppColors {
  /// Seed the light and dark schemes are generated from.
  static const Color seed = Color(0xFF00796B);

  /// Fixed semantic colour for destructive and error states.
  static const Color error = Color(0xFFB3261E);
}
