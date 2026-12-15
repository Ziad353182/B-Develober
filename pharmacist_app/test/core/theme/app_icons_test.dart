import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacist_app/core/theme/tokens/tokens.dart';
import 'package:yaml/yaml.dart';

/// Guards the icon vocabulary against the three ways it rots: a role pointing
/// at a file nobody shipped, a file shipped that no role uses, and an asset
/// that exists on disk but was never declared to the bundler.
void main() {
  const iconDirectory = 'assets/icons';

  /// Roles that intentionally share one drawing. Anything else sharing a path
  /// is a copy-paste slip.
  const intentionalDuplicates = <String>{
    'assets/icons/caret_right.svg', // forward and chevronEnd
    'assets/icons/file_text.svg', // prescription and fileText
    'assets/icons/magnifying_glass.svg', // search and notFound
  };

  late List<String> bundledFiles;
  late Set<String> declaredAssets;

  setUpAll(() {
    bundledFiles = Directory(iconDirectory)
        .listSync()
        .whereType<File>()
        .map((file) => file.path.replaceAll(r'\', '/'))
        .where(
          (path) =>
              path.endsWith('.svg') && !path.split('/').last.startsWith('._'),
        )
        .toList(growable: false);

    final pubspec = loadYaml(File('pubspec.yaml').readAsStringSync()) as Map;
    final assets = (pubspec['flutter'] as Map)['assets'] as List;
    declaredAssets = assets.cast<String>().toSet();
  });

  test('every role points at a file that exists', () {
    final missing = AppIcons.all
        .map((icon) => icon.assetPath)
        .where((path) => !File(path).existsSync())
        .toSet();

    expect(missing, isEmpty, reason: 'roles point at files that are not there');
  });

  test('every role is declared in pubspec.yaml', () {
    // A path can exist on disk and still be absent from the bundle, in which
    // case the icon is missing only in a built app — never in a test.
    final undeclared = AppIcons.all
        .map((icon) => icon.assetPath)
        .where(
          (path) => !declaredAssets.any(
            (asset) =>
                asset == path ||
                (asset.endsWith('/') && path.startsWith(asset)),
          ),
        )
        .toSet();

    expect(undeclared, isEmpty, reason: 'assets missing from the pubspec');
  });

  test('every bundled glyph is used by a role', () {
    final used = AppIcons.all.map((icon) => icon.assetPath).toSet();
    final unused = bundledFiles.toSet().difference(used);

    expect(
      unused,
      isEmpty,
      reason:
          'these files ship but no role uses them: remove them, or give them '
          'a role',
    );
  });

  test('no two roles share a drawing unintentionally', () {
    final counts = <String, int>{};
    for (final icon in AppIcons.all) {
      counts[icon.assetPath] = (counts[icon.assetPath] ?? 0) + 1;
    }

    final shared = counts.entries
        .where((entry) => entry.value > 1)
        .map((entry) => entry.key)
        .toSet();

    expect(shared.difference(intentionalDuplicates), isEmpty);
  });

  test('only the icons that point somewhere are directional', () {
    final directional = AppIcons.all
        .where((icon) => icon.isDirectional)
        .map((icon) => icon.assetPath)
        .toSet();

    // A camera or a bell mirrored in Arabic looks like a rendering bug, so the
    // flag is deliberately narrow.
    expect(directional, <String>{
      'assets/icons/caret_left.svg',
      'assets/icons/caret_right.svg',
    });
  });

  test('the artwork is tintable', () {
    // `AppIcon` tints with a `srcIn` colour filter, which only works if the
    // artwork defers its colour. A glyph with a baked-in fill would render
    // black whatever colour the call site asks for.
    for (final path in bundledFiles) {
      expect(
        File(path).readAsStringSync(),
        contains('currentColor'),
        reason: '$path has a baked-in fill and will ignore its colour',
      );
    }
  });
}
