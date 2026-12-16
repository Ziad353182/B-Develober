import 'package:material_ui/material_ui.dart';

/// One icon in the app's vocabulary: where its artwork lives, and whether it
/// points somewhere.
///
/// Deliberately not Flutter's `IconData`. The design ships SVG, and an
/// `IconData` is a codepoint in a font — carrying both would mean two ways to
/// name the same thing and two widgets to render them. One vocabulary.
@immutable
class AppIconData {
  const AppIconData(this.assetPath, {this.isDirectional = false});

  /// Path of the SVG under `assets/icons/`, as declared in `pubspec.yaml`.
  final String assetPath;

  /// Whether the glyph points along the reading direction.
  ///
  /// A back arrow points left in English and right in Arabic. Marking it here
  /// means `AppIcon` mirrors it, so no screen has to think about direction —
  /// and, just as importantly, so an icon that is *not* directional (a camera,
  /// a bell, a check) is never mirrored by accident.
  final bool isDirectional;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppIconData &&
          other.assetPath == assetPath &&
          other.isDirectional == isDirectional;

  @override
  int get hashCode => Object.hash(assetPath, isDirectional);

  @override
  String toString() => 'AppIconData($assetPath)';
}
