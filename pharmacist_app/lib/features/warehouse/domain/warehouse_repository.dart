import '../../../../core/result/result.dart';
import 'warehouse.dart';

/// Contract the presentation layer uses for Section 7. Implementations return
/// core [Result] values and never throw for expected failures.
abstract interface class WarehouseRepository {
  Future<Result<WarehouseDetails>> fetchWarehouseDetails(String warehouseId);

  Future<Result<List<WarehouseProduct>>> searchProducts(
    String warehouseId,
    String query,
  );

  Future<Result<CreditActivationRequest>> sendCreditActivationRequest(
    CreditActivationRequest request,
  );
}
