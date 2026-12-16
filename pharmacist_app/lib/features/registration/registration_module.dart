import '../../app/di/service_locator.dart';
import '../../core/error/failure_mapper.dart';
import 'data/datasources/demo_registration_remote_data_source.dart';
import 'data/datasources/registration_remote_data_source.dart';
import 'data/repositories/registration_repository_impl.dart';
import 'data/services/demo_licence_document_picker.dart';
import 'domain/repositories/registration_repository.dart';
import 'domain/services/licence_document_picker.dart';
import 'domain/usecases/submit_pharmacy_registration.dart';
import 'presentation/cubit/registration_cubit.dart';

/// Wires the registration feature.
///
/// **Two registrations here are stand-ins, and they are the only fabricated
/// things in the feature.** `DemoRegistrationRemoteDataSource` answers for an
/// endpoint that does not exist yet, and `DemoLicenceDocumentPicker` stands
/// in for a picker whose sheet the design has not drawn. Both sit behind the
/// interfaces above them: swapping each line for the real implementation
/// changes nothing in the repository, the cubit or any screen.
void registerRegistrationModule() {
  serviceLocator
    ..registerSingleton<RegistrationRemoteDataSource>(
      // TODO(backend): replace with the real data source once the
      // registration contract exists. See the class comment.
      const DemoRegistrationRemoteDataSource(),
    )
    ..registerSingleton<LicenceDocumentPicker>(
      // TODO(design): replace with a real picker once the sheet that offers
      // camera, gallery and files has been designed.
      const DemoLicenceDocumentPicker(),
    )
    ..registerSingleton<RegistrationRepository>(
      RegistrationRepositoryImpl(
        serviceLocator<RegistrationRemoteDataSource>(),
        serviceLocator<FailureMapper>(),
      ),
    )
    ..registerSingleton<SubmitPharmacyRegistration>(
      SubmitPharmacyRegistration(serviceLocator<RegistrationRepository>()),
    )
    // A factory: one cubit per visit to the form, so a submission that
    // failed is not still on screen the next time it is opened.
    ..registerFactory<RegistrationCubit>(
      () => RegistrationCubit(
        submitRegistration: serviceLocator<SubmitPharmacyRegistration>(),
        licencePicker: serviceLocator<LicenceDocumentPicker>(),
      ),
    );
}
