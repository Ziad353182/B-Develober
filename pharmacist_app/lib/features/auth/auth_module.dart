import '../../app/di/service_locator.dart';
import '../../core/error/failure_mapper.dart';
import 'data/datasources/auth_remote_data_source.dart';
import 'data/datasources/demo_auth_remote_data_source.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/usecases/sign_in_pharmacist.dart';
import 'presentation/cubit/login_cubit.dart';

/// Wires the authentication feature.
///
/// **One registration here is a stand-in, and it is the only fabricated thing
/// in the feature.** `DemoAuthRemoteDataSource` answers for an endpoint that
/// does not exist yet. It sits behind [AuthRemoteDataSource]: swapping that
/// one line for the real implementation changes nothing in the repository,
/// the cubit or the screen.
void registerAuthModule() {
  serviceLocator
    ..registerSingleton<AuthRemoteDataSource>(
      // TODO(backend): replace with the real data source once the sign-in
      // contract exists. See the class comment.
      const DemoAuthRemoteDataSource(),
    )
    ..registerSingleton<AuthRepository>(
      AuthRepositoryImpl(
        serviceLocator<AuthRemoteDataSource>(),
        serviceLocator<FailureMapper>(),
      ),
    )
    ..registerSingleton<SignInPharmacist>(
      SignInPharmacist(serviceLocator<AuthRepository>()),
    )
    // A factory: one cubit per visit to the form, so a sign-in that failed is
    // not still on screen the next time it is opened.
    ..registerFactory<LoginCubit>(
      () => LoginCubit(signIn: serviceLocator<SignInPharmacist>()),
    );
}
