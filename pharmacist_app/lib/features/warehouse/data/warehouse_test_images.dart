/// Bundled test artwork for warehouse product and promo image slots.
///
/// These are placeholders, not production assets: every file carries a visible
/// TEST mark. They use the same `imageUrl` fields a backend will populate,
/// through the `asset://` scheme [AppNetworkImage] understands. Replace the
/// seeded URLs with backend URLs when the real image source lands.
abstract final class WarehouseTestImages {
  static const String scheme = 'asset://';
  static const String _base = '${scheme}assets/test_images';

  static const String promo01 = '$_base/test_promo_01.png';
  static const String promo02 = '$_base/test_promo_02.png';
  static const String promo03 = '$_base/test_promo_03.png';
  static const String promo04 = '$_base/test_promo_04.png';

  static const String product01 = '$_base/test_product_01.png';
  static const String product02 = '$_base/test_product_02.png';
  static const String product03 = '$_base/test_product_03.png';

  static const List<String> promos = <String>[
    promo01,
    promo02,
    promo03,
    promo04,
  ];

  static const List<String> products = <String>[
    product01,
    product02,
    product03,
  ];

  /// Every bundled test image, for the asset test that checks each file is on
  /// disk, declared to the bundler, and within the size budget.
  static const List<String> all = <String>[...promos, ...products];
}
