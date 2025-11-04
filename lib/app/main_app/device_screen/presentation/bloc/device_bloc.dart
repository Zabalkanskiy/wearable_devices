import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/bluetooth_device.dart';
import '../../domain/usecases/scan_devices_usecase.dart';
import '../../domain/usecases/connect_device_usecase.dart';
import '../../domain/usecases/get_device_details_usecase.dart';
import '../../domain/repositories/bluetooth_repository.dart';
import '../../data/services/device_session_service.dart';
import 'device_event.dart';
import 'device_state.dart';

class DeviceBloc extends Bloc<DeviceEvent, DeviceAppState> {
  final ScanDevicesUseCase _scanDevicesUseCase;
  final ConnectDeviceUseCase _connectDeviceUseCase;
  final GetDeviceDetailsUseCase _getDeviceDetailsUseCase;
  final BluetoothRepository _bluetoothRepository;
  final DeviceSessionService _deviceSessionService;

  StreamSubscription? _wearableDataSubscription;

  DeviceBloc({
    required ScanDevicesUseCase scanDevicesUseCase,
    required ConnectDeviceUseCase connectDeviceUseCase,
    required GetDeviceDetailsUseCase getDeviceDetailsUseCase,
    required BluetoothRepository bluetoothRepository,
    required DeviceSessionService deviceSessionService,
  })  : _scanDevicesUseCase = scanDevicesUseCase,
        _connectDeviceUseCase = connectDeviceUseCase,
        _getDeviceDetailsUseCase = getDeviceDetailsUseCase,
        _bluetoothRepository = bluetoothRepository,
        _deviceSessionService = deviceSessionService,
        super(DeviceAppState.initial()) {
    on<StartScanningDevices>(_onStartScanningDevices);
    on<StopScanningDevices>(_onStopScanningDevices);
    on<ConnectToDevice>(_onConnectToDevice);
    on<DisconnectFromDevice>(_onDisconnectFromDevice);
    on<LoadDeviceDetails>(_onLoadDeviceDetails);
    on<LoadWearableData>(_onLoadWearableData);
    on<RefreshConnectedDevices>(_onRefreshConnectedDevices);
    on<RequestBluetoothPermissions>(_onRequestBluetoothPermissions);
    on<LoadSavedDevices>(_onLoadSavedDevices);
    on<SaveDeviceSession>(_onSaveDeviceSession);
    on<RemoveDeviceSession>(_onRemoveDeviceSession);
    on<AutoConnectToSavedDevices>(_onAutoConnectToSavedDevices);
  }

  Future<void> _onStartScanningDevices(
    StartScanningDevices event,
    Emitter<DeviceAppState> emit,
  ) async {
    try {
      print('DeviceBloc: Starting scan...');
      
      // Проверяем разрешения
      print('DeviceBloc: Checking permissions...');
      final hasPermissions = await _bluetoothRepository.hasPermissions();
      if (!hasPermissions) {
        print('DeviceBloc: No permissions, updating state');
        emit(state.copyWith(
          searchState: state.searchState.copyWith(
            hasPermissions: false,
            errorMessage: 'Bluetooth permissions are required to scan for devices',
          ),
        ));
        return;
      }

      // Проверяем, включен ли Bluetooth
      print('DeviceBloc: Checking Bluetooth enabled...');
      final isEnabled = await _bluetoothRepository.isBluetoothEnabled();
      if (!isEnabled) {
        print('DeviceBloc: Bluetooth not enabled, updating state');
        emit(state.copyWith(
          searchState: state.searchState.copyWith(
            isBluetoothEnabled: false,
            errorMessage: 'Please enable Bluetooth to scan for devices',
          ),
        ));
        return;
      }

      // Начинаем сканирование
      print('DeviceBloc: Starting scan, updating state to scanning');
      emit(state.copyWith(
        searchState: state.searchState.copyWith(
          isScanning: true,
          hasPermissions: true,
          isBluetoothEnabled: true,
          devices: [],
          errorMessage: null,
        ),
      ));

      print('DeviceBloc: Using emit.forEach for stream handling...');
      
      // Используем emit.forEach для правильной обработки stream
      await emit.forEach<List<BluetoothDevice>>(
        _scanDevicesUseCase.call(
          timeout: event.timeout,
          withServices: event.withServices,
        ),
        onData: (devices) {
          print('DeviceBloc: emit.forEach received \${devices.length} devices');
          return state.copyWith(
            searchState: state.searchState.copyWith(
              devices: devices,
              isScanning: true,
              errorMessage: null,
            ),
          );
        },
        onError: (error, stackTrace) {
          print('DeviceBloc: emit.forEach error: \$error');
          return state.copyWith(
            searchState: state.searchState.copyWith(
              isScanning: false,
              errorMessage: 'Scanning failed: \${error.toString()}',
            ),
          );
        },
      );
      
      // После завершения стрима - обновляем состояние как "не сканируем"
      print('DeviceBloc: Stream completed, stopping scan');
      if (!emit.isDone) {
        emit(state.copyWith(
          searchState: state.searchState.copyWith(
            isScanning: false,
          ),
        ));
      }
      
    } catch (e) {
      print('DeviceBloc: Exception during scan: \$e');
      if (!emit.isDone) {
        emit(state.copyWith(
          searchState: state.searchState.copyWith(
            isScanning: false,
            errorMessage: 'Failed to start scanning: \${e.toString()}',
          ),
        ));
      }
    }
  }

  Future<void> _onStopScanningDevices(
    StopScanningDevices event,
    Emitter<DeviceAppState> emit,
  ) async {
    try {
      print('DeviceBloc: Stopping scan...');
      await _scanDevicesUseCase.stopScanning();

      if (!emit.isDone) {
        emit(state.copyWith(
          searchState: state.searchState.copyWith(isScanning: false),
        ));
      }
    } catch (e) {
      print('DeviceBloc: Error stopping scan: \$e');
      if (!emit.isDone) {
        emit(state.copyWith(
          searchState: state.searchState.copyWith(
            isScanning: false,
            errorMessage: 'Failed to stop scanning: \${e.toString()}',
          ),
        ));
      }
    }
  }

  Future<void> _onConnectToDevice(
    ConnectToDevice event,
    Emitter<DeviceAppState> emit,
  ) async {
    try {
      emit(state.copyWith(
        connectionState: state.connectionState.copyWith(
          isConnecting: true,
          connectingDeviceId: event.deviceId,
          errorMessage: null,
        ),
      ));

      final success = await _connectDeviceUseCase.call(event.deviceId);
      if (!emit.isDone) {
        if (success) {
          final device = await _bluetoothRepository.getDeviceById(event.deviceId);
          if (device != null) {
            final connectedDevice = device.copyWith(isConnected: true);
            
            // Сохраняем сессию подключенного устройства
            try {
              await _deviceSessionService.saveConnectedDevice(connectedDevice);
            } catch (e) {
              print('Failed to save device session: $e');
            }
            
            emit(state.copyWith(
              connectionState: state.connectionState.copyWith(
                isConnecting: false,
                connectingDeviceId: null,
                connectedDevice: connectedDevice,
                errorMessage: null,
              ),
              savedDevicesState: state.savedDevicesState.copyWith(
                lastConnectedDevice: connectedDevice,
              ),
            ));
          } else {
            emit(state.copyWith(
              connectionState: state.connectionState.copyWith(
                isConnecting: false,
                connectingDeviceId: null,
                errorMessage: 'Device not found after connection',
              ),
            ));
          }
        } else {
          emit(state.copyWith(
            connectionState: state.connectionState.copyWith(
              isConnecting: false,
              connectingDeviceId: null,
              errorMessage: 'Failed to connect to device',
            ),
          ));
        }
      }
    } catch (e) {
      if (!emit.isDone) {
        emit(state.copyWith(
          connectionState: state.connectionState.copyWith(
            isConnecting: false,
            connectingDeviceId: null,
            errorMessage: 'Connection failed: ${e.toString()}',
          ),
        ));
      }
    }
  }



  Future<void> _onDisconnectFromDevice(
    DisconnectFromDevice event,
    Emitter<DeviceAppState> emit,
  ) async {
    try {
      final success = await _bluetoothRepository.disconnectFromDevice(event.deviceId);
      if (!emit.isDone) {
        if (success) {
          // Удаляем сессию при отключении
          try {
            await _deviceSessionService.removeConnectedDevice(event.deviceId);
          } catch (e) {
            print('Failed to remove device session: $e');
          }
          
          emit(state.copyWith(
            connectionState: state.connectionState.copyWith(
              connectedDevice: null,
              errorMessage: null,
            ),
            savedDevicesState: state.savedDevicesState.copyWith(
              lastConnectedDevice: null,
            ),
            wearableDataState: WearableDataState.initial(),
          ));
        } else {
          emit(state.copyWith(
            connectionState: state.connectionState.copyWith(
              errorMessage: 'Failed to disconnect from device',
            ),
          ));
        }
      }
    } catch (e) {
      if (!emit.isDone) {
        emit(state.copyWith(
          connectionState: state.connectionState.copyWith(
            errorMessage: 'Disconnection failed: ${e.toString()}',
          ),
        ));
      }
    }
  }

  Future<void> _onLoadDeviceDetails(
    LoadDeviceDetails event,
    Emitter<DeviceAppState> emit,
  ) async {
    try {
      emit(state.copyWith(
        detailsState: state.detailsState.copyWith(
          isLoading: true,
          errorMessage: null,
        ),
      ));

      final result = await _getDeviceDetailsUseCase.call(event.deviceId);
      
      if (!emit.isDone) {
        final device = result['device'];
        final details = result['details'];

        emit(state.copyWith(
          detailsState: state.detailsState.copyWith(
            isLoading: false,
            device: device,
            details: details,
            errorMessage: null,
          ),
        ));
      }
    } catch (e) {
      if (!emit.isDone) {
        emit(state.copyWith(
          detailsState: state.detailsState.copyWith(
            isLoading: false,
            errorMessage: 'Failed to load device details: \${e.toString()}',
          ),
        ));
      }
    }
  }

  Future<void> _onLoadWearableData(
    LoadWearableData event,
    Emitter<DeviceAppState> emit,
  ) async {
    try {
      emit(state.copyWith(
        wearableDataState: state.wearableDataState.copyWith(
          isLoading: true,
          errorMessage: null,
        ),
      ));

      // Получаем информацию об устройстве
      final device = await _bluetoothRepository.getDeviceById(event.deviceId);
      if (device == null) {
        if (!emit.isDone) {
          emit(state.copyWith(
            wearableDataState: state.wearableDataState.copyWith(
              isLoading: false,
              errorMessage: 'Device with ID \${event.deviceId} not found',
            ),
          ));
        }
        return;
      }

      // Получаем данные с носимого устройства
      final wearableData = await _bluetoothRepository.getWearableData(event.deviceId);
      if (wearableData == null) {
        if (!emit.isDone) {
          emit(state.copyWith(
            wearableDataState: state.wearableDataState.copyWith(
              isLoading: false,
              errorMessage: 'No wearable data available for device \${device.displayName}. Make sure the device is connected.',
            ),
          ));
        }
        return;
      }

      if (!emit.isDone) {
        emit(state.copyWith(
          wearableDataState: state.wearableDataState.copyWith(
            isLoading: false,
            device: device,
            wearableData: wearableData,
            errorMessage: null,
          ),
        ));

        // Запускаем стрим данных, если нужно
        if (event.startStreaming) {
          _startWearableDataStream(event.deviceId, emit);
        }
      }
    } catch (e) {
      if (!emit.isDone) {
        emit(state.copyWith(
          wearableDataState: state.wearableDataState.copyWith(
            isLoading: false,
            errorMessage: 'Failed to load wearable data: \${e.toString()}',
          ),
        ));
      }
    }
  }

  void _startWearableDataStream(String deviceId, Emitter<DeviceAppState> emit) {
    _wearableDataSubscription?.cancel();
    
    _wearableDataSubscription = _bluetoothRepository
        .getWearableDataStream(deviceId)
        .listen(
      (wearableData) {
        if (!emit.isDone) {
          emit(state.copyWith(
            wearableDataState: state.wearableDataState.copyWith(
              wearableData: wearableData,
              isStreaming: true,
            ),
          ));
        }
      },
      onError: (error) {
        if (!emit.isDone) {
          emit(state.copyWith(
            wearableDataState: state.wearableDataState.copyWith(
              isStreaming: false,
              errorMessage: 'Data stream error: \${error.toString()}',
            ),
          ));
        }
      },
    );
  }

  Future<void> _onRefreshConnectedDevices(
    RefreshConnectedDevices event,
    Emitter<DeviceAppState> emit,
  ) async {
    try {
      final connectedDevices = await _bluetoothRepository.getConnectedDevices();
      if (!emit.isDone) {
        emit(state.copyWith(
          searchState: state.searchState.copyWith(
            devices: connectedDevices,
            isScanning: false,
            errorMessage: null,
          ),
        ));
      }
    } catch (e) {
      if (!emit.isDone) {
        emit(state.copyWith(
          searchState: state.searchState.copyWith(
            errorMessage: 'Failed to refresh connected devices: \${e.toString()}',
          ),
        ));
      }
    }
  }

  Future<void> _onRequestBluetoothPermissions(
    RequestBluetoothPermissions event,
    Emitter<DeviceAppState> emit,
  ) async {
    try {
      final granted = await _bluetoothRepository.requestPermissions();
      if (!emit.isDone) {
        emit(state.copyWith(
          searchState: state.searchState.copyWith(
            hasPermissions: granted,
            errorMessage: granted ? null : 'Bluetooth permissions were denied',
          ),
        ));
      }
    } catch (e) {
      if (!emit.isDone) {
        emit(state.copyWith(
          searchState: state.searchState.copyWith(
            errorMessage: 'Failed to request permissions: \${e.toString()}',
          ),
        ));
      }
    }
  }

  Future<void> _onLoadSavedDevices(
    LoadSavedDevices event,
    Emitter<DeviceAppState> emit,
  ) async {
    try {
      emit(state.copyWith(
        savedDevicesState: state.savedDevicesState.copyWith(
          isLoading: true,
          errorMessage: null,
        ),
      ));

      final savedDevices = await _deviceSessionService.getSavedDevices();
      final lastConnectedDevice = await _deviceSessionService.getLastConnectedDevice();

      if (!emit.isDone) {
        emit(state.copyWith(
          savedDevicesState: state.savedDevicesState.copyWith(
            isLoading: false,
            savedDevices: savedDevices,
            lastConnectedDevice: lastConnectedDevice,
            errorMessage: null,
          ),
        ));
      }
    } catch (e) {
      if (!emit.isDone) {
        emit(state.copyWith(
          savedDevicesState: state.savedDevicesState.copyWith(
            isLoading: false,
            errorMessage: 'Failed to load saved devices: ${e.toString()}',
          ),
        ));
      }
    }
  }

  Future<void> _onSaveDeviceSession(
    SaveDeviceSession event,
    Emitter<DeviceAppState> emit,
  ) async {
    try {
      await _deviceSessionService.saveConnectedDevice(event.device);
      
      if (!emit.isDone) {
        final savedDevices = await _deviceSessionService.getSavedDevices();
        emit(state.copyWith(
          savedDevicesState: state.savedDevicesState.copyWith(
            savedDevices: savedDevices,
            lastConnectedDevice: event.device,
          ),
        ));
      }
    } catch (e) {
      if (!emit.isDone) {
        emit(state.copyWith(
          savedDevicesState: state.savedDevicesState.copyWith(
            errorMessage: 'Failed to save device session: ${e.toString()}',
          ),
        ));
      }
    }
  }

  Future<void> _onRemoveDeviceSession(
    RemoveDeviceSession event,
    Emitter<DeviceAppState> emit,
  ) async {
    try {
      await _deviceSessionService.removeConnectedDevice(event.deviceId);
      
      if (!emit.isDone) {
        final savedDevices = await _deviceSessionService.getSavedDevices();
        final lastConnectedDevice = await _deviceSessionService.getLastConnectedDevice();
        
        emit(state.copyWith(
          savedDevicesState: state.savedDevicesState.copyWith(
            savedDevices: savedDevices,
            lastConnectedDevice: lastConnectedDevice,
          ),
        ));
      }
    } catch (e) {
      if (!emit.isDone) {
        emit(state.copyWith(
          savedDevicesState: state.savedDevicesState.copyWith(
            errorMessage: 'Failed to remove device session: ${e.toString()}',
          ),
        ));
      }
    }
  }

  Future<void> _onAutoConnectToSavedDevices(
    AutoConnectToSavedDevices event,
    Emitter<DeviceAppState> emit,
  ) async {
    try {
      final lastConnectedDevice = await _deviceSessionService.getLastConnectedDevice();
      
      if (lastConnectedDevice != null) {
        // Проверяем разрешения и Bluetooth
        final hasPermissions = await _bluetoothRepository.hasPermissions();
        final isBluetoothEnabled = await _bluetoothRepository.isBluetoothEnabled();
        
        if (hasPermissions && isBluetoothEnabled) {
          // Пытаемся подключиться к последнему устройству
          emit(state.copyWith(
            connectionState: state.connectionState.copyWith(
              isConnecting: true,
              connectingDeviceId: lastConnectedDevice.id,
              errorMessage: null,
            ),
          ));

          final success = await _connectDeviceUseCase.call(lastConnectedDevice.id);
          
          if (!emit.isDone) {
            if (success) {
              final device = await _bluetoothRepository.getDeviceById(lastConnectedDevice.id);
              if (device != null) {
                final connectedDevice = device.copyWith(isConnected: true);
                
                emit(state.copyWith(
                  connectionState: state.connectionState.copyWith(
                    isConnecting: false,
                    connectingDeviceId: null,
                    connectedDevice: connectedDevice,
                    errorMessage: null,
                  ),
                  savedDevicesState: state.savedDevicesState.copyWith(
                    lastConnectedDevice: connectedDevice,
                  ),
                ));
              } else {
                emit(state.copyWith(
                  connectionState: state.connectionState.copyWith(
                    isConnecting: false,
                    connectingDeviceId: null,
                    errorMessage: 'Previously connected device not found',
                  ),
                ));
              }
            } else {
              emit(state.copyWith(
                connectionState: state.connectionState.copyWith(
                  isConnecting: false,
                  connectingDeviceId: null,
                  errorMessage: 'Failed to auto-connect to saved device',
                ),
              ));
            }
          }
        }
      }
    } catch (e) {
      if (!emit.isDone) {
        emit(state.copyWith(
          connectionState: state.connectionState.copyWith(
            isConnecting: false,
            connectingDeviceId: null,
            errorMessage: 'Auto-connect failed: ${e.toString()}',
          ),
        ));
      }
    }
  }

  @override
  Future<void> close() {
    _wearableDataSubscription?.cancel();
    return super.close();
  }
}