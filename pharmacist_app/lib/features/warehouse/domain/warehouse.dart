import 'package:equatable/equatable.dart';

/// Credit standing of a warehouse with the platform.
enum CreditStatus { notActivated, requested, active, rejected }

/// One supplying warehouse.
final class Warehouse extends Equatable {
  const Warehouse({
    required this.id,
    required this.name,
    required this.distanceKm,
    required this.coversArea,
    required this.creditStatus,
  });

  final String id;
  final String name;
  final double distanceKm;
  final String coversArea;
  final CreditStatus creditStatus;

  @override
  List<Object?> get props => <Object?>[
    id,
    name,
    distanceKm,
    coversArea,
    creditStatus,
  ];

  Warehouse copyWith({CreditStatus? creditStatus}) {
    return Warehouse(
      id: id,
      name: name,
      distanceKm: distanceKm,
      coversArea: coversArea,
      creditStatus: creditStatus ?? this.creditStatus,
    );
  }
}

/// One sellable product inside a warehouse. [stockPacks] is null when the
/// stock level is unknown.
final class WarehouseProduct extends Equatable {
  const WarehouseProduct({
    required this.id,
    required this.name,
    required this.activeIngredient,
    required this.pricePerPack,
    required this.discountPercent,
    this.stockPacks,
    this.imageUrl,
  });

  final String id;
  final String name;
  final String activeIngredient;
  final double pricePerPack;

  /// Discount percent applied to [pricePerPack], from 0 to 100.
  final double discountPercent;
  final int? stockPacks;
  final String? imageUrl;

  @override
  List<Object?> get props => <Object?>[
    id,
    name,
    activeIngredient,
    pricePerPack,
    discountPercent,
    stockPacks,
    imageUrl,
  ];
}

/// One banner in a warehouse's promo carousel.
///
/// The seam real promo data will arrive through: the repository supplies
/// these with the details, and the carousel renders whatever it is given.
/// A null [imageUrl] renders the design-system placeholder, which is how
/// placeholder promos look until real artwork lands.
final class WarehousePromo extends Equatable {
  const WarehousePromo({required this.id, this.imageUrl, this.semanticLabel});

  final String id;
  final String? imageUrl;
  final String? semanticLabel;

  @override
  List<Object?> get props => <Object?>[id, imageUrl, semanticLabel];
}

/// A warehouse together with its product list and promo banners.
final class WarehouseDetails extends Equatable {
  const WarehouseDetails({
    required this.warehouse,
    required this.products,
    this.promotions = const <WarehousePromo>[],
  });

  final Warehouse warehouse;
  final List<WarehouseProduct> products;
  final List<WarehousePromo> promotions;

  @override
  List<Object?> get props => <Object?>[warehouse, products, promotions];
}

/// Request to activate credit terms for one warehouse.
final class CreditActivationRequest extends Equatable {
  const CreditActivationRequest({required this.warehouseId, this.note});

  final String warehouseId;
  final String? note;

  @override
  List<Object?> get props => <Object?>[warehouseId, note];
}
