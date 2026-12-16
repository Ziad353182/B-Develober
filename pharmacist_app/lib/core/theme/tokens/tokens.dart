/// The design tokens, in one import.
///
/// A widget needs most of these at once — a colour, a radius, a gap and a text
/// style for the same box — so they are re-exported together. Import the
/// barrel from widgets and screens; import a single file only inside the theme,
/// where the dependency is worth stating.
library;

export 'app_borders.dart';
export 'app_colors.dart';
export 'app_dimensions.dart';
export 'app_durations.dart';
export 'app_icon_data.dart';
export 'app_icons.dart';
export 'app_images.dart';
export 'app_radius.dart';
export 'app_shadows.dart';
export 'app_spacing.dart';
export 'app_typography.dart';
