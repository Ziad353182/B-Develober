import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/tokens/tokens.dart';

/// Renders an [AppIconData].
///
/// The app's only icon widget. It takes the place of Flutter's `Icon`, which
/// draws a font codepoint and cannot render the design's SVG set.
///
/// Three behaviours are worth knowing:
///
/// * **Colour follows the ambient `IconTheme`** when none is given, so an icon
///   inside a button, a list tile or an app bar picks up that surface's colour
///   without the call site repeating it.
/// * **It is invisible to screen readers unless you label it.** An icon beside
///   a label would otherwise be announced twice, and a decorative glyph would
///   be announced as nothing at all. Pass [semanticLabel] only when the icon is
///   the *only* thing conveying its meaning.
/// * **Directional glyphs mirror themselves** in Arabic, driven by
///   [AppIconData.isDirectional]. Never wrap one in a `Transform` as well.
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.icon, {
    this.size,
    this.color,
    this.semanticLabel,
    super.key,
  });

  final AppIconData icon;

  /// Defaults to [AppDimensions.iconMd], then to the ambient `IconTheme` size.
  final double? size;

  /// Defaults to the ambient `IconTheme` colour, then to the primary text tone.
  final Color? color;

  /// What a screen reader says. Leave it null for a decorative icon — one whose
  /// meaning is already carried by a label or a tooltip beside it.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final iconTheme = IconTheme.of(context);
    final resolvedSize = size ?? iconTheme.size ?? AppDimensions.iconMd;
    final resolvedColor = color ?? iconTheme.color ?? AppColors.textPrimary;

    final picture = SvgPicture.asset(
      icon.assetPath,
      height: resolvedSize,
      width: resolvedSize,
      // The artwork is drawn with `fill="currentColor"`, so one filter tints
      // the whole glyph rather than each path carrying a colour.
      colorFilter: ColorFilter.mode(resolvedColor, BlendMode.srcIn),
      matchTextDirection: icon.isDirectional,
      // A missing or malformed asset must not take the screen down: a
      // pharmacist loses a glyph, not the order they were accepting. The test
      // suite is what catches a bad path; this is the floor under it.
      errorBuilder: (context, error, stackTrace) {
        assert(false, 'Missing icon asset ${icon.assetPath}: $error');
        return SizedBox.square(dimension: resolvedSize);
      },
      // Occupies its final size while the vector is parsed, so a row does not
      // jump once the glyph arrives.
      placeholderBuilder: (context) => SizedBox.square(dimension: resolvedSize),
    );

    if (semanticLabel == null) {
      return ExcludeSemantics(child: picture);
    }

    return Semantics(label: semanticLabel, image: true, child: picture);
  }
}
