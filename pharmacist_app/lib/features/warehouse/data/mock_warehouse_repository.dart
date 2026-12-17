import '../../../../core/error/failure.dart';
import '../../../../core/result/result.dart';
import '../domain/warehouse.dart';
import '../domain/warehouse_repository.dart';
import '../domain/warehouse_rules.dart';
import 'warehouse_test_images.dart';

/// Deterministic in-memory repository with realistic Arabic sample data.
/// No randomness and no network.
final class MockWarehouseRepository implements WarehouseRepository {
  MockWarehouseRepository({this.simulateFailure = false}) {
    _warehouses = _seedWarehouses();
    _products = _seedProducts();
  }

  static const String primaryWarehouseId = 'wh-001';
  static const String activeWarehouseId = 'wh-002';
  static const String rejectedWarehouseId = 'wh-003';

  /// When true, every call returns an unexpected failure. Test seam for the
  /// cubit error states.
  final bool simulateFailure;

  late final Map<String, Warehouse> _warehouses;
  late final Map<String, List<WarehouseProduct>> _products;
  int _creditRequestCallCount = 0;

  /// Number of credit activation calls that reached this repository.
  int get creditRequestCallCount => _creditRequestCallCount;

  Failure _notFound(String field) {
    return Failure.validation(
      fieldErrors: <String, List<String>>{
        field: const <String>['not_found'],
      },
    );
  }

  @override
  Future<Result<WarehouseDetails>> fetchWarehouseDetails(
    String warehouseId,
  ) async {
    if (simulateFailure) {
      return const FailureResult(
        Failure.unexpected(debugMessage: 'mock failure'),
      );
    }
    final warehouse = _warehouses[warehouseId];
    final products = _products[warehouseId];
    if (warehouse == null || products == null) {
      return FailureResult(_notFound('warehouseId'));
    }
    return Success(
      WarehouseDetails(
        warehouse: warehouse,
        products: List<WarehouseProduct>.unmodifiable(products),
        promotions: List<WarehousePromo>.unmodifiable(
          _promotions[warehouseId] ?? const <WarehousePromo>[],
        ),
      ),
    );
  }

  @override
  Future<Result<List<WarehouseProduct>>> searchProducts(
    String warehouseId,
    String query,
  ) async {
    if (simulateFailure) {
      return const FailureResult(
        Failure.unexpected(debugMessage: 'mock failure'),
      );
    }
    final products = _products[warehouseId];
    if (products == null || !_warehouses.containsKey(warehouseId)) {
      return FailureResult(_notFound('warehouseId'));
    }
    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) {
      return Success(List<WarehouseProduct>.unmodifiable(products));
    }
    final matches = products
        .where(
          (product) =>
              product.name.toLowerCase().contains(normalizedQuery) ||
              product.activeIngredient.toLowerCase().contains(normalizedQuery),
        )
        .toList();
    return Success(List<WarehouseProduct>.unmodifiable(matches));
  }

  @override
  Future<Result<CreditActivationRequest>> sendCreditActivationRequest(
    CreditActivationRequest request,
  ) async {
    _creditRequestCallCount += 1;
    if (simulateFailure) {
      return const FailureResult(
        Failure.unexpected(debugMessage: 'mock failure'),
      );
    }
    final warehouse = _warehouses[request.warehouseId];
    if (warehouse == null) {
      return FailureResult(_notFound('warehouseId'));
    }
    if (!CreditRequestRule.canRequestCredit(warehouse.creditStatus)) {
      return const FailureResult(
        Failure.validation(
          fieldErrors: <String, List<String>>{
            'creditStatus': <String>['blocked'],
          },
        ),
      );
    }
    _warehouses[request.warehouseId] = warehouse.copyWith(
      creditStatus: CreditStatus.requested,
    );
    return Success(request);
  }

  Map<String, Warehouse> _seedWarehouses() {
    return <String, Warehouse>{
      primaryWarehouseId: const Warehouse(
        id: primaryWarehouseId,
        name: 'مخزن النور الطبي',
        distanceKm: 6.2,
        coversArea: 'القاهرة والجيزة',
        creditStatus: CreditStatus.notActivated,
      ),
      activeWarehouseId: const Warehouse(
        id: activeWarehouseId,
        name: 'مخزن الشفاء للتوزيع',
        distanceKm: 11.5,
        coversArea: 'الدلتا',
        creditStatus: CreditStatus.active,
      ),
      rejectedWarehouseId: const Warehouse(
        id: rejectedWarehouseId,
        name: 'مخزن الأمل للأدوية',
        distanceKm: 4.0,
        coversArea: 'الإسكندرية',
        creditStatus: CreditStatus.rejected,
      ),
    };
  }

  /// Promos for the primary warehouse: generated test banners behind the same
  /// seam real promo data will use.
  static const Map<String, List<WarehousePromo>>
  _promotions = <String, List<WarehousePromo>>{
    primaryWarehouseId: <WarehousePromo>[
      WarehousePromo(id: 'promo-001', imageUrl: WarehouseTestImages.promo01),
      WarehousePromo(id: 'promo-002', imageUrl: WarehouseTestImages.promo02),
      WarehousePromo(id: 'promo-003', imageUrl: WarehouseTestImages.promo03),
      WarehousePromo(id: 'promo-004', imageUrl: WarehouseTestImages.promo04),
    ],
  };

  Map<String, List<WarehouseProduct>> _seedProducts() {
    return <String, List<WarehouseProduct>>{
      primaryWarehouseId: <WarehouseProduct>[
        const WarehouseProduct(
          id: 'prod-001',
          name: 'باراسيتامول 500 مجم',
          activeIngredient: 'باراسيتامول',
          pricePerPack: 45,
          discountPercent: 0,
          stockPacks: 120,
          imageUrl: WarehouseTestImages.product01,
        ),
        const WarehouseProduct(
          id: 'prod-002',
          name: 'أوميبرازول 20 مجم',
          activeIngredient: 'أوميبرازول',
          pricePerPack: 85,
          discountPercent: 10,
          stockPacks: 80,
        ),
        const WarehouseProduct(
          id: 'prod-003',
          name: 'أموكسيسيلين 500 مجم',
          activeIngredient: 'أموكسيسيلين',
          pricePerPack: 120,
          discountPercent: 12.5,
          stockPacks: 45,
          imageUrl: WarehouseTestImages.product02,
        ),
        const WarehouseProduct(
          id: 'prod-004',
          name: 'لوراتادين 10 مجم',
          activeIngredient: 'لوراتادين',
          pricePerPack: 60,
          discountPercent: 0,
          stockPacks: 3,
        ),
        const WarehouseProduct(
          id: 'prod-005',
          name: 'فيتامين د3 1000 وحدة',
          activeIngredient: 'فيتامين د',
          pricePerPack: 150,
          discountPercent: 20,
          stockPacks: 9,
        ),
        const WarehouseProduct(
          id: 'prod-006',
          name: 'ميتفورمين 850 مجم',
          activeIngredient: 'ميتفورمين',
          pricePerPack: 95,
          discountPercent: 15,
        ),
        const WarehouseProduct(
          id: 'prod-007',
          name: 'كريم مرطب للبشرة',
          activeIngredient: 'بانثينول',
          pricePerPack: 140,
          discountPercent: 33,
          stockPacks: 25,
        ),
        const WarehouseProduct(
          id: 'prod-008',
          name: 'شراب كحة بالأعشاب',
          activeIngredient: 'جوايفينيسين',
          pricePerPack: 70,
          discountPercent: 5,
          stockPacks: 60,
        ),
        const WarehouseProduct(
          id: 'prod-009',
          name: 'أزيثروميسين 250 مجم',
          activeIngredient: 'أزيثروميسين',
          pricePerPack: 210,
          discountPercent: 25,
          stockPacks: 18,
          imageUrl: WarehouseTestImages.product03,
        ),
      ],
      activeWarehouseId: <WarehouseProduct>[
        const WarehouseProduct(
          id: 'prod-101',
          name: 'باراسيتامول 500 مجم',
          activeIngredient: 'باراسيتامول',
          pricePerPack: 40,
          discountPercent: 5,
          stockPacks: 200,
        ),
        const WarehouseProduct(
          id: 'prod-102',
          name: 'أوميبرازول 20 مجم',
          activeIngredient: 'أوميبرازول',
          pricePerPack: 78,
          discountPercent: 0,
          stockPacks: 10,
        ),
      ],
      rejectedWarehouseId: <WarehouseProduct>[
        const WarehouseProduct(
          id: 'prod-201',
          name: 'إيبوبروفين 400 مجم',
          activeIngredient: 'إيبوبروفين',
          pricePerPack: 55,
          discountPercent: 8,
          stockPacks: 30,
        ),
      ],
    };
  }
}
