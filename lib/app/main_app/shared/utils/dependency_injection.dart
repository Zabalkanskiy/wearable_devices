import 'package:get_it/get_it.dart';
import '../../auth_screen/data/repositories/auth_repository_impl.dart';
import '../../auth_screen/data/repositories/preferences_repository_impl.dart';
import '../../auth_screen/domain/repositories/auth_repository.dart';
import '../../auth_screen/domain/repositories/preferences_repository.dart';
import '../../auth_screen/domain/usecases/login_with_email_usecase.dart';
import '../../auth_screen/domain/usecases/register_user_usecase.dart';
import '../../auth_screen/domain/usecases/logout_usecase.dart';
import '../../auth_screen/domain/usecases/check_auth_status_usecase.dart';
import '../../auth_screen/presentation/bloc/auth_bloc.dart';
import '../../sources/auth_source/auth_source.dart';
import '../../sources/storage_source/storage_source.dart';

final GetIt getIt = GetIt.instance;

Future<void> configureDependencies() async {
  // Sources
  getIt.registerLazySingleton<StorageSource>(() => StorageSource());
  getIt.registerLazySingleton<AuthSource>(() => AuthSource(getIt<StorageSource>()));

  // Repositories
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      getIt<AuthSource>(),
      getIt<StorageSource>(),
    ),
  );

  getIt.registerLazySingleton<PreferencesRepository>(
    () => PreferencesRepositoryImpl(
      getIt<StorageSource>(),
    ),
  );

  // Use Cases
  getIt.registerLazySingleton<LoginWithEmailUseCase>(
    () => LoginWithEmailUseCase(getIt<AuthRepository>()),
  );

  getIt.registerLazySingleton<RegisterUserUseCase>(
    () => RegisterUserUseCase(getIt<AuthRepository>()),
  );

  getIt.registerLazySingleton<LogoutUseCase>(
    () => LogoutUseCase(getIt<AuthRepository>()),
  );

  getIt.registerLazySingleton<CheckAuthStatusUseCase>(
    () => CheckAuthStatusUseCase(getIt<AuthRepository>()),
  );

  // BLoCs
  getIt.registerFactory<AuthBloc>(
    () => AuthBloc(
      loginWithEmailUseCase: getIt<LoginWithEmailUseCase>(),
      registerUserUseCase: getIt<RegisterUserUseCase>(),
      logoutUseCase: getIt<LogoutUseCase>(),
      checkAuthStatusUseCase: getIt<CheckAuthStatusUseCase>(),
    ),
  );
}