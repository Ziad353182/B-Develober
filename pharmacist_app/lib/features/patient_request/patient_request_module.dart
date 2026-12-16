import '../../app/di/service_locator.dart';
import '../../core/logging/app_logger.dart';
import 'data/mock_patient_request_repository.dart';
import 'domain/patient_request_repository.dart';
import 'presentation/cubits/chosen_order/chosen_order_cubit.dart';
import 'presentation/cubits/patient_request_list/patient_request_list_cubit.dart';
import 'presentation/cubits/send_offer/send_offer_cubit.dart';

/// Wiring for the patient request feature, following the composition-root
/// pattern in service_locator.dart: the repository is a singleton behind its
/// interface, cubits are factories because each screen owns a fresh one.
///
/// The list cubit needs no clock argument: it defaults to the device time
/// and ticks the countdowns itself. Tests inject a fixed clock instead.
void registerPatientRequestModule() {
  if (!serviceLocator.isRegistered<PatientRequestRepository>()) {
    serviceLocator.registerSingleton<PatientRequestRepository>(
      MockPatientRequestRepository(),
    );
  }
  if (!serviceLocator.isRegistered<PatientRequestListCubit>()) {
    serviceLocator.registerFactory<PatientRequestListCubit>(
      () => PatientRequestListCubit(
        serviceLocator<PatientRequestRepository>(),
        logger: _loggerOrNull(),
      ),
    );
  }
  if (!serviceLocator.isRegistered<ChosenOrderCubit>()) {
    serviceLocator.registerFactory<ChosenOrderCubit>(
      () => ChosenOrderCubit(
        serviceLocator<PatientRequestRepository>(),
        logger: _loggerOrNull(),
      ),
    );
  }
  if (!serviceLocator.isRegistered<SendOfferCubit>()) {
    serviceLocator.registerFactoryParam<SendOfferCubit, String, void>(
      (requestId, _) => SendOfferCubit(
        serviceLocator<PatientRequestRepository>(),
        requestId: requestId,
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
