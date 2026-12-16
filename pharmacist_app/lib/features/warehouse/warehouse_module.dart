import '../../app/di/service_locator.dart';
import '../../core/logging/app_logger.dart';
import 'data/mock_warehouse_repository.dart';
import 'domain/warehouse_repository.dart';
import 'presentation/cubits/credit_request/credit_request_cubit.dart';
import 'presentation/cubits/warehouse_details/warehouse_details_cubit.dart';

/// Wiring for the warehouse feature, following the composition-root pattern
/// in service_locator.dart: the repository is a singleton behind its
/// interface, cubits are factories because each screen owns a fresh one.
void registerWarehouseModule() {
  if (!serviceLocator.isRegistered<WarehouseRepository>()) {
    serviceLocator.registerSingleton<WarehouseRepository>(
      MockWarehouseRepository(),
    );
  }
  if (!serviceLocator.isRegistered<WarehouseDetailsCubit>()) {
    serviceLocator.registerFactory<WarehouseDetailsCubit>(
      () => WarehouseDetailsCubit(
        serviceLocator<WarehouseRepository>(),
        logger: _loggerOrNull(),
      ),
    );
  }
  if (!serviceLocator.isRegistered<CreditRequestCubit>()) {
    serviceLocator.registerFactory<CreditRequestCubit>(
      () => CreditRequestCubit(
        serviceLocator<WarehouseRepository>(),
        logger: _loggerOrNull(),
      ),
    );
  }
}

/// The core logger when the composition root registered one. Tests register
/// modules without it and cubits then simply do not log.
AppLogger? _loggerOrNull() {
  return serviceLocator.isRegistered<AppLogger>()
      ? serviceLocator<AppLogger>()
      : null;
}
