import '../../app/di/service_locator.dart';
import '../../core/config/app_config.dart';
import '../../core/error/failure_mapper.dart';
import '../../core/logging/app_logger.dart';
import '../../core/network/api_client.dart';
import '../../core/storage/secure_storage_service.dart';
import 'data/datasources/auth_remote_data_source.dart';
import 'data/datasources/auth_session_store.dart';
import 'data/datasources/demo_auth_remote_data_source.dart';
import 'data/datasources/remote_auth_data_source.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/session_token_provider.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/usecases/request_password_reset.dart';
import 'domain/usecases/sign_in_pharmacist.dart';
import 'presentation/cubit/login_cubit.dart';
import 'presentation/cubit/password_recovery_cubit.dart';

/// Wires the authentication feature.
///
/// The data source is chosen by whether there is a backend to talk to.
/// `API_BASE_URL` is injected by `--dart-define-from-file` and is empty in
/// every environment today, so the demo source is what actually runs; the
/// moment a URL is supplied, [RemoteAuthDataSource] takes over and nothing
/// above the data source changes.
///
/// This is a switch rather than a `TODO` on purpose. A comment telling the
/// next person to swap a line is a step that gets forgotten; a condition on
/// the configuration cannot be.
void registerAuthModule() {
  final hasBackend = serviceLocator<AppConfig>().apiBaseUrl.isNotEmpty;

  serviceLocator
    ..registerSingleton<AuthSessionStore>(
      AuthSessionStore(serviceLocator<SecureStorageService>()),
    )
    ..registerSingleton<AuthRemoteDataSource>(
      hasBackend
          ? RemoteAuthDataSource(serviceLocator<ApiClient>())
          : const DemoAuthRemoteDataSource(),
    )
    ..registerSingleton<SessionTokenProvider>(
      SessionTokenProvider(
        serviceLocator<AuthSessionStore>(),
        serviceLocator<AuthRemoteDataSource>(),
        serviceLocator<AppLogger>(),
      ),
    )
    ..registerSingleton<AuthRepository>(
      AuthRepositoryImpl(
        serviceLocator<AuthRemoteDataSource>(),
        serviceLocator<FailureMapper>(),
        serviceLocator<AuthSessionStore>(),
      ),
    )
    ..registerSingleton<SignInPharmacist>(
      SignInPharmacist(serviceLocator<AuthRepository>()),
    )
    ..registerSingleton<RequestPasswordReset>(
      RequestPasswordReset(serviceLocator<AuthRepository>()),
    )
    // A factory: one cubit per visit to the form, so a sign-in that failed is
    // not still on screen the next time it is opened.
    ..registerFactory<LoginCubit>(
      () => LoginCubit(signIn: serviceLocator<SignInPharmacist>()),
    )
    ..registerFactory<PasswordRecoveryCubit>(
      () => PasswordRecoveryCubit(
        request: serviceLocator<RequestPasswordReset>(),
      ),
    );
}
