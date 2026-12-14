import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_dimensions.dart';

/// The borders the design draws.
///
/// Collected so a component never writes `Border.all` with its own width: the
/// design uses exactly two widths — a hairline and the emphasis border — and a
/// third would be visible. The hairline is `BorderSide`'s own default width, so
/// the sides that use it say nothing about width; see
/// `AppDimensions.dividerThickness` for the value it has to stay in step with.
abstract final class AppBorders {
  /// Hairline around a card, a field at rest, or a list row.
  static const BorderSide side = BorderSide(color: AppColors.borderDefault);

  /// Hairline with more contrast, for a control that must read as interactive.
  static const BorderSide sideStrong = BorderSide(
    color: AppColors.borderStrong,
  );

  /// The focused state of a field, and the selected state of a choice.
  static const BorderSide sideBrand = BorderSide(
    color: AppColors.borderBrand,
    width: AppDimensions.emphasisBorderWidth,
  );

  /// A field whose value the backend or a validator rejected.
  static const BorderSide sideError = BorderSide(
    color: AppColors.statusErrorBase,
    width: AppDimensions.emphasisBorderWidth,
  );

  /// Outline of a button in the outline variant, which uses the brand colour
  /// at hairline width rather than the emphasis width a focused field gets.
  static const BorderSide sideBrandHairline = BorderSide(
    color: AppColors.borderBrand,
  );

  static const Border all = Border.fromBorderSide(side);
  static const Border allStrong = Border.fromBorderSide(sideStrong);
  static const Border allBrand = Border.fromBorderSide(sideBrand);
  static const Border allError = Border.fromBorderSide(sideError);

  /// Divider under a header or between the rows of a list.
  static const Border bottom = Border(bottom: side);
}
