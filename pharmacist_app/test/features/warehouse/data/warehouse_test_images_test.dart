import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacist_app/features/warehouse/data/mock_warehouse_repository.dart';
import 'package:pharmacist_app/features/warehouse/data/warehouse_test_images.dart';

void main() {
  group('WarehouseTestImages', () {
    test('every test image exists, is declared, and stays within budget', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(WarehouseTestImages.all.toSet(), hasLength(7));

      for (final url in WarehouseTestImages.all) {
        expect(url, startsWith(WarehouseTestImages.scheme));
        final relativePath = url.substring(WarehouseTestImages.scheme.length);
        final file = File(relativePath);
        expect(file.existsSync(), isTrue, reason: relativePath);
        expect(pubspec, contains('- $relativePath'));

        final bytes = file.readAsBytesSync();
        final (width, height) = _pngSize(bytes);
        if (WarehouseTestImages.promos.contains(url)) {
          expect((width, height), (800, 320), reason: relativePath);
          expect(
            bytes.length,
            lessThanOrEqualTo(64 * 1024),
            reason: '$relativePath: ${bytes.length} bytes',
          );
        } else {
          expect((width, height), (256, 256), reason: relativePath);
          expect(
            bytes.length,
            lessThanOrEqualTo(16 * 1024),
            reason: '$relativePath: ${bytes.length} bytes',
          );
        }
      }
    });

    test(
      'mock warehouse fills product and promo slots through imageUrl',
      () async {
        final repository = MockWarehouseRepository();
        final result = await repository.fetchWarehouseDetails(
          MockWarehouseRepository.primaryWarehouseId,
        );
        final details = result.valueOrNull!;

        expect(
          details.promotions.map((promo) => promo.imageUrl).toList(),
          WarehouseTestImages.promos,
        );
        final productImages = details.products
            .map((product) => product.imageUrl)
            .whereType<String>()
            .toList();
        expect(productImages, WarehouseTestImages.products);
        expect(
          productImages.where((url) => url.contains('example.invalid')),
          isEmpty,
        );
      },
    );
  });
}

(int, int) _pngSize(Uint8List bytes) {
  final data = ByteData.sublistView(bytes);
  return (data.getUint32(16), data.getUint32(20));
}
