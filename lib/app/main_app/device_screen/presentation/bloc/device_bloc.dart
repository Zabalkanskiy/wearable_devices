import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/bluetooth_device.dart' as domain;
import '../../domain/usecases/scan_devices_usecase.dart';
import '../../domain/usecases/connect_device_usecase.dart';
import '../../domain/usecases/get_device_details_usecase.dart';
import '../../domain/repositories/bluetooth_repository.dart';
import 'device_event.dart';
import 'device_state.dart';

class DeviceBloc extends Bloc<DeviceEvent, DeviceState> {
  final ScanDevicesUseCase _scanDevicesUseCase;
  final ConnectDeviceUseCase _connectDeviceUseCase;
  final GetDeviceDetailsUseCase _getDeviceDetailsUseCase;
  final BluetoothRepository _bluetoothRepository;

  StreamSubscription? _scanSubscription;

  DeviceBloc({
    required ScanDevicesUseCase scanDevicesUseCase,
    required ConnectDeviceUseCase connectDeviceUseCase,
    required GetDeviceDetailsUseCase getDeviceDetailsUseCase,
    required BluetoothRepository bluetoothRepository,
  })  : _scanDevicesUseCase = scanDevicesUseCase,
        _connectDeviceUseCase = connectDeviceUseCase,
        _getDeviceDetailsUseCase = getDeviceDetailsUseCase,
        _bluetoothRepository = bluetoothRepository,
        super(DeviceInitial()) {
    on<StartScanningDevices>(_onStartScanningDevices);
    on<StopScanningDevices>(_onStopScanningDevices);
    on<ConnectToDevice>(_onConnectToDevice);
    on<DisconnectFromDevice>(_onDisconnectFromDevice);
    on<LoadDeviceDetails>(_onLoadDeviceDetails);
    on<LoadWearableData>(_onLoadWearableData);
    on<RefreshConnectedDevices>(_onRefreshConnectedDevices);
    on<RequestBluetoothPermissions>(_onRequestBluetoothPermissions);
  }

  Future<void> _onStartScanningDevices(
    StartScanningDevices event,
    Emitter<DeviceState> emit,
  ) async {
    try {
      emit(DeviceLoading());

      // Проверяем разрешения
      final hasPermissions = await _bluetoothRepository.hasPermissions();
      if (!hasPermissions) {
        emit(DevicePermissionRequired('Bluetooth permissions are required to scan for devices'));
        return;
      }

      // Проверяем, включен ли Bluetooth
      final isEnabled = await _bluetoothRepository.isBluetoothEnabled();
      if (!isEnabled) {
        emit(DeviceBluetoothDisabled('Please enable Bluetooth to scan for devices'));
        return;
      }

      // Начинаем сканирование
      emit(DeviceScanning(devices: [], isScanning: true));

      // Отменяем предыдущую подписку
      await _scanSubscription?.cancel();
      _scanSubscription = null;

      // Используем emit.forEach для правильной обработки stream
      await emit.forEach<List<domain.BluetoothDevice>>(
        _scanDevicesUseCase.call(
          timeout: event.timeout,
          withServices: event.withServices,
        ),
        onData: (devices) => DeviceScanning(devices: devices, isScanning: true),
        onError: (error, stackTrace) => DeviceError('Scanning failed: ${error.toString()}'),
      );
    } catch (e) {
      if (!emit.isDone) {
        emit(DeviceError('Failed to start scanning: ${e.toString()}'));
      }
    }
  }

  Future<void> _onStopScanningDevices(
    StopScanningDevices event,
    Emitter<DeviceState> emit,
  ) async {
    try {
      await _scanSubscription?.cancel();
      _scanSubscription = null;
      await _scanDevicesUseCase.stopScanning();

      if (state is DeviceScanning && !emit.isDone) {
        final currentState = state as DeviceScanning;
        emit(DeviceScanning(devices: currentState.devices, isScanning: false));
      }
    } catch (e) {
      if (!emit.isDone) {
        emit(DeviceError('Failed to stop scanning: ${e.toString()}'));
      }
    }
  }

  Future<void> _onConnectToDevice(
    ConnectToDevice event,
    Emitter<DeviceState> emit,
  ) async {
    try {
      emit(DeviceConnecting(event.deviceId));

      final success = await _connectDeviceUseCase.call(event.deviceId);
      if (!emit.isDone) {
        if (success) {
          final device = await _bluetoothRepository.getDeviceById(event.deviceId);
          if (device != null) {
            // Сначала показываем, что устройство подключено
            emit(DeviceConnected(device.copyWith(isConnected: true)));
            
            // Затем автоматически загружаем детали устройства
            try {
              final result = await _getDeviceDetailsUseCase.call(event.deviceId);
              if (!emit.isDone) {
                final updatedDevice = result['device'];
                final details = result['details'];
                emit(DeviceDetailsLoaded(device: updatedDevice, details: details));
              }
            } catch (detailsError) {
              if (!emit.isDone) {
                emit(DeviceError('Connected but failed to load device details: ${detailsError.toString()}'));
              }
            }
          } else {
            emit(DeviceError('Device not found after connection'));
          }
        } else {
          emit(DeviceError('Failed to connect to device'));
        }
      }
    } catch (e) {
      if (!emit.isDone) {
        emit(DeviceError('Connection failed: ${e.toString()}'));
      }
    }
  }

  Future<void> _onDisconnectFromDevice(
    DisconnectFromDevice event,
    Emitter<DeviceState> emit,
  ) async {
    try {
      emit(DeviceLoading());

      final success = await _bluetoothRepository.disconnectFromDevice(event.deviceId);
      if (!emit.isDone) {
        if (success) {
          emit(DeviceDisconnected(event.deviceId));
        } else {
          emit(DeviceError('Failed to disconnect from device'));
        }
      }
    } catch (e) {
      if (!emit.isDone) {
        emit(DeviceError('Disconnection failed: ${e.toString()}'));
      }
    }
  }

  Future<void> _onLoadDeviceDetails(
    LoadDeviceDetails event,
    Emitter<DeviceState> emit,
  ) async {
    try {
      emit(DeviceLoading());

      final result = await _getDeviceDetailsUseCase.call(event.deviceId);
      
      if (!emit.isDone) {
        final device = result['device'];
        final details = result['details'];

        emit(DeviceDetailsLoaded(device: device, details: details));
      }
    } catch (e) {
      if (!emit.isDone) {
        emit(DeviceError('Failed to load device details: ${e.toString()}'));
      }
    }
  }

  Future<void> _onRefreshConnectedDevices(
    RefreshConnectedDevices event,
    Emitter<DeviceState> emit,
  ) async {
    try {
      emit(DeviceLoading());

      final connectedDevices = await _bluetoothRepository.getConnectedDevices();
      if (!emit.isDone) {
        emit(DeviceScanning(devices: connectedDevices, isScanning: false));
      }
    } catch (e) {
      if (!emit.isDone) {
        emit(DeviceError('Failed to refresh connected devices: ${e.toString()}'));
      }
    }
  }

  Future<void> _onLoadWearableData(
    LoadWearableData event,
    Emitter<DeviceState> emit,
  ) async {
    try {
      emit(DeviceLoading());

      // Получаем информацию об устройстве
      final device = await _bluetoothRepository.getDeviceById(event.deviceId);
      if (device == null) {
        if (!emit.isDone) {
          emit(DeviceError('Device with ID ${event.deviceId} not found'));
        }
        return;
      }

      // Получаем данные с носимого устройства
      final wearableData = await _bluetoothRepository.getWearableData(event.deviceId);
      if (wearableData == null) {
        if (!emit.isDone) {
          emit(DeviceError('No wearable data available for device ${device.displayName}. Make sure the device is connected.'));
        }
        return;
      }

      if (!emit.isDone) {
        emit(WearableDataLoaded(device: device, wearableData: wearableData));
      }
    } catch (e) {
      if (!emit.isDone) {
        emit(DeviceError('Failed to load wearable data: ${e.toString()}'));
      }
    }
  }

  Future<void> _onRequestBluetoothPermissions(
    RequestBluetoothPermissions event,
    Emitter<DeviceState> emit,
  ) async {
    try {
      emit(DeviceLoading());

      final granted = await _bluetoothRepository.requestPermissions();
      if (!emit.isDone) {
        if (granted) {
          emit(DeviceInitial());
        } else {
          emit(DevicePermissionRequired('Bluetooth permissions were denied'));
        }
      }
    } catch (e) {
      if (!emit.isDone) {
        emit(DeviceError('Failed to request permissions: ${e.toString()}'));
      }
    }
  }

  @override
  Future<void> close() {
    _scanSubscription?.cancel();
    return super.close();
  }
}