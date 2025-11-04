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
import '../../device_screen/data/repositories/bluetooth_repository_impl.dart';
import '../../device_screen/data/services/device_session_service.dart';
import '../../device_screen/domain/repositories/bluetooth_repository.dart';
import '../../device_screen/domain/usecases/scan_devices_usecase.dart';
import '../../device_screen/domain/usecases/connect_device_usecase.dart';
import '../../device_screen/domain/usecases/get_device_details_usecase.dart';
import '../../device_screen/presentation/bloc/device_bloc.dart';
import '../../sources/auth_source/auth_source.dart';
import '../../sources/storage_source/storage_source.dart';
import '../../sources/bluetooth_source/bluetooth_source.dart';
import '../../sources/mock_device_source/mock_device_source.dart';

final GetIt getIt = GetIt.instance;

Future<void> configureDependencies() async {
  // Sources
  getIt.registerLazySingleton<StorageSource>(() => StorageSource());
  getIt.registerLazySingleton<AuthSource>(() => AuthSource(getIt<StorageSource>()));
  getIt.registerLazySingleton<BluetoothSource>(() => BluetoothSource());
  getIt.registerLazySingleton<MockDeviceSource>(() => MockDeviceSource());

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

  getIt.registerLazySingleton<BluetoothRepository>(
    () => BluetoothRepositoryImpl(
      getIt<BluetoothSource>(),
      getIt<MockDeviceSource>(),
    ),
  );

  // Services
  getIt.registerLazySingleton<DeviceSessionService>(
    () => DeviceSessionService(getIt<StorageSource>()),
  );

  // Use Cases - Auth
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

  // Use Cases - Device
  getIt.registerLazySingleton<ScanDevicesUseCase>(
    () => ScanDevicesUseCase(getIt<BluetoothRepository>()),
  );

  getIt.registerLazySingleton<ConnectDeviceUseCase>(
    () => ConnectDeviceUseCase(getIt<BluetoothRepository>()),
  );

  getIt.registerLazySingleton<GetDeviceDetailsUseCase>(
    () => GetDeviceDetailsUseCase(getIt<BluetoothRepository>()),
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

  getIt.registerFactory<DeviceBloc>(
    () => DeviceBloc(
      scanDevicesUseCase: getIt<ScanDevicesUseCase>(),
      connectDeviceUseCase: getIt<ConnectDeviceUseCase>(),
      getDeviceDetailsUseCase: getIt<GetDeviceDetailsUseCase>(),
      bluetoothRepository: getIt<BluetoothRepository>(),
      deviceSessionService: getIt<DeviceSessionService>(),
    ),
  );
}