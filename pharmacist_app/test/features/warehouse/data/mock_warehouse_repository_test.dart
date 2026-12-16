import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacist_app/core/error/failure.dart';
import 'package:pharmacist_app/features/warehouse/data/mock_warehouse_repository.dart';
import 'package:pharmacist_app/features/warehouse/domain/warehouse.dart';
import 'package:pharmacist_app/features/warehouse/domain/warehouse_rules.dart';

void main() {
  group('MockWarehouseRepository details', () {
    test('primary warehouse returns at least eight products', () async {
      final repository = MockWarehouseRepository();

      final result = await repository.fetchWarehouseDetails(
        MockWarehouseRepository.primaryWarehouseId,
      );
      final details = result.valueOrNull!;

      expect(details.warehouse.name, 'مخزن النور الطبي');
      expect(details.warehouse.creditStatus, CreditStatus.notActivated);
      expect(details.products.length, greaterThanOrEqualTo(8));
    });

    test('primary warehouse seed includes a low stock product', () async {
      final repository = MockWarehouseRepository();

      final result = await repository.fetchWarehouseDetails(
        MockWarehouseRepository.primaryWarehouseId,
      );
      final lowStock = result.valueOrNull!.products
          .where(LowStockRule.isLowStock)
          .toList();

      expect(lowStock, isNotEmpty);
      expect(lowStock.first.id, 'prod-004');
      expect(lowStock.first.stockPacks, 3);
    });

    test('second warehouse has active credit for contrast', () async {
      final repository = MockWarehouseRepository();

      final result = await repository.fetchWarehouseDetails(
        MockWarehouseRepository.activeWarehouseId,
      );

      expect(result.valueOrNull?.warehouse.creditStatus, CreditStatus.active);
      expect(result.valueOrNull?.products, hasLength(2));
    });

    test(
      'primary warehouse carries placeholder promos through the seam',
      () async {
        final repository = MockWarehouseRepository();

        final primary = await repository.fetchWarehouseDetails(
          MockWarehouseRepository.primaryWarehouseId,
        );
        final other = await repository.fetchWarehouseDetails(
          MockWarehouseRepository.activeWarehouseId,
        );

        expect(primary.valueOrNull?.promotions, hasLength(4));
        expect(other.valueOrNull?.promotions, isEmpty);
      },
    );

    test('unknown warehouse fails validation', () async {
      final repository = MockWarehouseRepository();

      final result = await repository.fetchWarehouseDetails('wh-404');

      expect(result.failureOrNull, isA<ValidationFailure>());
    });

    test('simulateFailure returns the unexpected failure', () async {
      final repository = MockWarehouseRepository(simulateFailure: true);

      final result = await repository.fetchWarehouseDetails(
        MockWarehouseRepository.primaryWarehouseId,
      );

      expect(result.failureOrNull, isA<UnexpectedFailure>());
    });
  });

  group('MockWarehouseRepository search', () {
    test('search matches product names in Arabic', () async {
      final repository = MockWarehouseRepository();

      final result = await repository.searchProducts(
        MockWarehouseRepository.primaryWarehouseId,
        'بارا',
      );

      expect(result.valueOrNull!.single.id, 'prod-001');
    });

    test('search also matches the active ingredient', () async {
      final repository = MockWarehouseRepository();

      final result = await repository.searchProducts(
        MockWarehouseRepository.primaryWarehouseId,
        'بانثينول',
      );

      expect(result.valueOrNull!.single.id, 'prod-007');
    });

    test('blank search returns every product in the warehouse', () async {
      final repository = MockWarehouseRepository();

      final result = await repository.searchProducts(
        MockWarehouseRepository.primaryWarehouseId,
        '   ',
      );

      expect(result.valueOrNull, hasLength(9));
    });

    test('search with no match returns an empty success list', () async {
      final repository = MockWarehouseRepository();

      final result = await repository.searchProducts(
        MockWarehouseRepository.primaryWarehouseId,
        'دواء غير موجود',
      );

      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull, isEmpty);
    });
  });

  group('MockWarehouseRepository credit requests', () {
    test('not activated warehouse can send a credit request', () async {
      final repository = MockWarehouseRepository();
      const request = CreditActivationRequest(
        warehouseId: MockWarehouseRepository.primaryWarehouseId,
        note: 'نرغب في تفعيل شروط الائتمان',
      );

      final result = await repository.sendCreditActivationRequest(request);
      final after = await repository.fetchWarehouseDetails(
        MockWarehouseRepository.primaryWarehouseId,
      );

      expect(result.valueOrNull, request);
      expect(after.valueOrNull?.warehouse.creditStatus, CreditStatus.requested);
      expect(repository.creditRequestCallCount, 1);
    });

    test('a second request is blocked while the first is pending', () async {
      final repository = MockWarehouseRepository();
      const request = CreditActivationRequest(
        warehouseId: MockWarehouseRepository.primaryWarehouseId,
      );
      await repository.sendCreditActivationRequest(request);

      final second = await repository.sendCreditActivationRequest(request);

      expect(second.failureOrNull, isA<ValidationFailure>());
    });

    test('rejected warehouse may send a new credit request', () async {
      final repository = MockWarehouseRepository();
      const request = CreditActivationRequest(
        warehouseId: MockWarehouseRepository.rejectedWarehouseId,
        note: 'إعادة تقديم بعد استكمال الأوراق',
      );

      final result = await repository.sendCreditActivationRequest(request);

      expect(result.valueOrNull, request);
    });

    test('active warehouse is blocked from sending a credit request', () async {
      final repository = MockWarehouseRepository();
      const request = CreditActivationRequest(
        warehouseId: MockWarehouseRepository.activeWarehouseId,
      );

      final result = await repository.sendCreditActivationRequest(request);

      expect(result.failureOrNull, isA<ValidationFailure>());
    });

    test('unknown warehouse credit request fails validation', () async {
      final repository = MockWarehouseRepository();
      const request = CreditActivationRequest(warehouseId: 'wh-404');

      final result = await repository.sendCreditActivationRequest(request);

      expect(result.failureOrNull, isA<ValidationFailure>());
    });
  });
}
