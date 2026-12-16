import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacist_app/features/warehouse/domain/warehouse.dart';
import 'package:pharmacist_app/features/warehouse/domain/warehouse_rules.dart';

WarehouseProduct buildProduct({
  double pricePerPack = 100,
  double discountPercent = 0,
  int? stockPacks,
}) {
  return WarehouseProduct(
    id: 'prod-test',
    name: 'منتج تجريبي',
    activeIngredient: 'مادة فعالة',
    pricePerPack: pricePerPack,
    discountPercent: discountPercent,
    stockPacks: stockPacks,
  );
}

void main() {
  group('CreditRequestRule', () {
    test('request is allowed when credit is not activated', () {
      expect(
        CreditRequestRule.canRequestCredit(CreditStatus.notActivated),
        isTrue,
      );
    });

    test('request is allowed again after a rejection', () {
      expect(CreditRequestRule.canRequestCredit(CreditStatus.rejected), isTrue);
    });

    test('request is blocked while a request is pending', () {
      expect(
        CreditRequestRule.canRequestCredit(CreditStatus.requested),
        isFalse,
      );
    });

    test('request is blocked when credit is already active', () {
      expect(CreditRequestRule.canRequestCredit(CreditStatus.active), isFalse);
    });
  });

  group('DiscountPricingRule', () {
    test('discounts the pack price by the percent', () {
      expect(
        DiscountPricingRule.discountedPrice(
          pricePerPack: 250,
          discountPercent: 12.5,
        ),
        218.75,
      );
    });

    test('rounds the discounted price to two decimals', () {
      expect(
        DiscountPricingRule.discountedPrice(
          pricePerPack: 199.99,
          discountPercent: 15,
        ),
        169.99,
      );
      expect(
        DiscountPricingRule.discountedPrice(
          pricePerPack: 99.99,
          discountPercent: 33,
        ),
        66.99,
      );
    });

    test('zero discount keeps the pack price', () {
      expect(
        DiscountPricingRule.discountedPrice(
          pricePerPack: 45,
          discountPercent: 0,
        ),
        45,
      );
    });

    test('full discount brings the price to zero', () {
      expect(
        DiscountPricingRule.discountedPrice(
          pricePerPack: 80,
          discountPercent: 100,
        ),
        0,
      );
    });

    test('a discount above one hundred percent clamps to zero', () {
      expect(
        DiscountPricingRule.discountedPrice(
          pricePerPack: 80,
          discountPercent: 150,
        ),
        0,
      );
    });

    test('a negative discount clamps back to the full price', () {
      expect(
        DiscountPricingRule.discountedPrice(
          pricePerPack: 80,
          discountPercent: -25,
        ),
        80,
      );
    });

    test('effective discount percent normalizes non-finite inputs', () {
      expect(DiscountPricingRule.effectiveDiscountPercent(double.nan), 0);
      expect(
        DiscountPricingRule.effectiveDiscountPercent(double.infinity),
        100,
      );
      expect(
        DiscountPricingRule.effectiveDiscountPercent(double.negativeInfinity),
        0,
      );
      expect(DiscountPricingRule.effectiveDiscountPercent(12.5), 12.5);
      expect(DiscountPricingRule.effectiveDiscountPercent(150), 100);
    });

    test('a NaN discount percent keeps the full price', () {
      expect(
        DiscountPricingRule.discountedPrice(
          pricePerPack: 80,
          discountPercent: double.nan,
        ),
        80,
      );
    });

    test('infinite discount percents clamp to the bounds', () {
      expect(
        DiscountPricingRule.discountedPrice(
          pricePerPack: 80,
          discountPercent: double.infinity,
        ),
        0,
      );
      expect(
        DiscountPricingRule.discountedPrice(
          pricePerPack: 80,
          discountPercent: double.negativeInfinity,
        ),
        80,
      );
    });

    test('a non-finite pack price discounts to zero', () {
      for (final price in <double>[
        double.nan,
        double.infinity,
        double.negativeInfinity,
      ]) {
        expect(
          DiscountPricingRule.discountedPrice(
            pricePerPack: price,
            discountPercent: 25,
          ),
          0,
          reason: 'price: $price',
        );
      }
    });

    test('a negative pack price discounts to zero, never below', () {
      expect(
        DiscountPricingRule.discountedPrice(
          pricePerPack: -50,
          discountPercent: 10,
        ),
        0,
      );
      expect(
        DiscountPricingRule.discountedPrice(
          pricePerPack: -50,
          discountPercent: 0,
        ),
        0,
      );
      expect(
        DiscountPricingRule.discountedPriceForProduct(
          buildProduct(pricePerPack: -50, discountPercent: 25),
        ),
        0,
      );
    });

    test('product helper delegates to the same pricing rule', () {
      final product = buildProduct(pricePerPack: 200, discountPercent: 25);

      expect(DiscountPricingRule.discountedPriceForProduct(product), 150);
    });
  });

  group('LowStockRule', () {
    test('threshold is the named constant value', () {
      expect(LowStockRule.thresholdPacks, 10);
    });

    test('stock below the threshold is low', () {
      expect(LowStockRule.isLowStock(buildProduct(stockPacks: 9)), isTrue);
      expect(LowStockRule.isLowStock(buildProduct(stockPacks: 0)), isTrue);
    });

    test('stock at the threshold is not low', () {
      expect(LowStockRule.isLowStock(buildProduct(stockPacks: 10)), isFalse);
      expect(LowStockRule.isLowStock(buildProduct(stockPacks: 120)), isFalse);
    });

    test('unknown stock is not flagged low', () {
      expect(LowStockRule.isLowStock(buildProduct()), isFalse);
    });

    test('negative stock reads as zero packs, never a negative count', () {
      expect(LowStockRule.safeStockPacks(buildProduct(stockPacks: -3)), 0);
      expect(LowStockRule.isLowStock(buildProduct(stockPacks: -3)), isTrue);
      expect(LowStockRule.safeStockPacks(buildProduct()), isNull);
      expect(LowStockRule.safeStockPacks(buildProduct(stockPacks: 7)), 7);
    });
  });

  group('WarehouseDistanceRule', () {
    test('negative and non-finite distances read as zero kilometres', () {
      expect(WarehouseDistanceRule.safeKm(-2), 0);
      expect(WarehouseDistanceRule.safeKm(double.nan), 0);
      expect(WarehouseDistanceRule.safeKm(double.infinity), 0);
      expect(WarehouseDistanceRule.safeKm(double.negativeInfinity), 0);
    });

    test('a usable distance passes through unchanged', () {
      expect(WarehouseDistanceRule.safeKm(6.2), 6.2);
      expect(WarehouseDistanceRule.safeKm(0), 0);
    });
  });
}
