import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacist_app/core/theme/tokens/tokens.dart';
import 'package:yaml/yaml.dart';

/// The same three guards `app_icons_test.dart` puts on the icon vocabulary,
/// applied to the illustrations: a name pointing at a file nobody shipped, and
/// a file on disk that was never declared to the bundler — which is missing
/// only in a built app and never in a test.
void main() {
  late Set<String> declaredAssets;

  setUpAll(() {
    final pubspec = loadYaml(File('pubspec.yaml').readAsStringSync()) as Map;
    final assets = (pubspec['flutter'] as Map)['assets'] as List;
    declaredAssets = assets.cast<String>().toSet();
  });

  test('every illustration points at a file that exists', () {
    final missing = AppImages.all
        .where((path) => !File(path).existsSync())
        .toSet();

    expect(missing, isEmpty, reason: 'illustrations that are not there');
  });

  test('every illustration is declared in pubspec.yaml', () {
    final undeclared = AppImages.all
        .where((path) => !declaredAssets.contains(path))
        .toSet();

    expect(undeclared, isEmpty, reason: 'assets missing from the pubspec');
  });

  test('every shipped illustration is used by a name', () {
    const directory = 'assets/images';
    final shipped = Directory(directory)
        .listSync(recursive: true)
        .whereType<File>()
        .map((file) => file.path.replaceAll(r'\', '/'))
        .where((path) => !path.endsWith('.DS_Store'))
        .toSet();

    expect(shipped.difference(AppImages.all.toSet()), isEmpty);
  });
}
