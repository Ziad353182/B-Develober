import 'warehouse.dart';

/// Credit requests are allowed only before activation or after a rejection.
/// Active and already-requested warehouses must not submit again.
abstract final class CreditRequestRule {
  static bool canRequestCredit(CreditStatus status) {
    return status == CreditStatus.notActivated ||
        status == CreditStatus.rejected;
  }

  static bool isBlocked(CreditStatus status) {
    return !canRequestCredit(status);
  }
}

/// Discounted price arithmetic with explicit rounding to two decimals, so
/// the amount shown to the pharmacy never depends on float artifacts.
abstract final class DiscountPricingRule {
  /// The percent every consumer may safely read: NaN reads as no discount
  /// and an infinite percent clamps to its bound, matching the price math
  /// below. Badge labels round this value, so a non-finite percent must
  /// never reach them raw.
  static double effectiveDiscountPercent(double discountPercent) {
    return discountPercent.isNaN ? 0.0 : discountPercent.clamp(0.0, 100.0);
  }

  static double discountedPrice({
    required double pricePerPack,
    required double discountPercent,
  }) {
    // Non-finite inputs have no meaningful discount: an infinite percent
    // clamps to its bound, while NaN would poison the result, so a NaN
    // percent reads as no discount and a non-finite price as zero.
    final safePrice = pricePerPack.isFinite && pricePerPack > 0
        ? pricePerPack
        : 0.0;
    final clampedDiscount = effectiveDiscountPercent(discountPercent);
    final raw = safePrice * (1 - clampedDiscount / 100);
    return (raw * 100).round() / 100;
  }

  static double discountedPriceForProduct(WarehouseProduct product) {
    return discountedPrice(
      pricePerPack: product.pricePerPack,
      discountPercent: product.discountPercent,
    );
  }
}

/// Low stock flag. The threshold is named here so the stock rule flips in
/// one place when the business value changes.
abstract final class LowStockRule {
  static const int thresholdPacks = 10;

  /// The stock count a label may show: unknown stays null, a negative
  /// count reads as zero packs instead of a negative number.
  static int? safeStockPacks(WarehouseProduct product) {
    final stock = product.stockPacks;
    if (stock == null) {
      return null;
    }
    return stock < 0 ? 0 : stock;
  }

  static bool isLowStock(WarehouseProduct product) {
    final stock = safeStockPacks(product);
    return stock != null && stock < thresholdPacks;
  }
}

/// Distance values a label may show: negative and non-finite distances
/// read as zero kilometres instead of broken formatting.
abstract final class WarehouseDistanceRule {
  static double safeKm(double distanceKm) {
    return distanceKm.isFinite && distanceKm > 0 ? distanceKm : 0.0;
  }
}
