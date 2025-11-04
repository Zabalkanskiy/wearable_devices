import '../../domain/entities/bluetooth_device.dart';
import '../../domain/entities/wearable_data.dart';

// Составное состояние приложения
class DeviceAppState {
  final SearchState searchState;
  final DeviceConnectionState connectionState;
  final DetailsState detailsState;
  final WearableDataState wearableDataState;
  final SavedDevicesState savedDevicesState;
  final ErrorState? errorState;

  const DeviceAppState({
    required this.searchState,
    required this.connectionState,
    required this.detailsState,
    required this.wearableDataState,
    required this.savedDevicesState,
    this.errorState,
  });

  DeviceAppState copyWith({
    SearchState? searchState,
    DeviceConnectionState? connectionState,
    DetailsState? detailsState,
    WearableDataState? wearableDataState,
    SavedDevicesState? savedDevicesState,
    ErrorState? errorState,
  }) {
    return DeviceAppState(
      searchState: searchState ?? this.searchState,
      connectionState: connectionState ?? this.connectionState,
      detailsState: detailsState ?? this.detailsState,
      wearableDataState: wearableDataState ?? this.wearableDataState,
      savedDevicesState: savedDevicesState ?? this.savedDevicesState,
      errorState: errorState,
    );
  }

  // Фабричный метод для начального состояния
  factory DeviceAppState.initial() {
    return DeviceAppState(
      searchState: SearchState.initial(),
      connectionState: DeviceConnectionState.initial(),
      detailsState: DetailsState.initial(),
      wearableDataState: WearableDataState.initial(),
      savedDevicesState: SavedDevicesState.initial(),
    );
  }
}

// Состояние поиска устройств
class SearchState {
  final bool isScanning;
  final bool hasPermissions;
  final bool isBluetoothEnabled;
  final List<BluetoothDevice> devices;
  final String? errorMessage;

  const SearchState({
    required this.isScanning,
    required this.hasPermissions,
    required this.isBluetoothEnabled,
    required this.devices,
    this.errorMessage,
  });

  SearchState copyWith({
    bool? isScanning,
    bool? hasPermissions,
    bool? isBluetoothEnabled,
    List<BluetoothDevice>? devices,
    String? errorMessage,
  }) {
    return SearchState(
      isScanning: isScanning ?? this.isScanning,
      hasPermissions: hasPermissions ?? this.hasPermissions,
      isBluetoothEnabled: isBluetoothEnabled ?? this.isBluetoothEnabled,
      devices: devices ?? this.devices,
      errorMessage: errorMessage,
    );
  }

  factory SearchState.initial() {
    return const SearchState(
      isScanning: false,
      hasPermissions: true,
      isBluetoothEnabled: true,
      devices: [],
    );
  }

  // Вспомогательные геттеры для UI
  bool get canScan => hasPermissions && isBluetoothEnabled;
  bool get needsPermissions => !hasPermissions;
  bool get needsBluetooth => !isBluetoothEnabled;
  bool get hasDevices => devices.isNotEmpty;
}

// Состояние подключения
class DeviceConnectionState {
  final BluetoothDevice? connectedDevice;
  final String? connectingDeviceId;
  final bool isConnecting;
  final String? errorMessage;

  const DeviceConnectionState({
    this.connectedDevice,
    this.connectingDeviceId,
    required this.isConnecting,
    this.errorMessage,
  });

  DeviceConnectionState copyWith({
    BluetoothDevice? connectedDevice,
    String? connectingDeviceId,
    bool? isConnecting,
    String? errorMessage,
  }) {
    return DeviceConnectionState(
      connectedDevice: connectedDevice,
      connectingDeviceId: connectingDeviceId,
      isConnecting: isConnecting ?? this.isConnecting,
      errorMessage: errorMessage,
    );
  }

  factory DeviceConnectionState.initial() {
    return const DeviceConnectionState(isConnecting: false);
  }

  // Вспомогательные геттеры
  bool get hasConnectedDevice => connectedDevice != null;
  bool get isConnectingToDevice => isConnecting && connectingDeviceId != null;
  
  bool isConnectingTo(String deviceId) {
    return isConnecting && connectingDeviceId == deviceId;
  }
  
  bool isConnectedTo(String deviceId) {
    return connectedDevice?.id == deviceId;
  }
}

// Состояние деталей устройства
class DetailsState {
  final BluetoothDevice? device;
  final Map<String, dynamic>? details;
  final bool isLoading;
  final String? errorMessage;

  const DetailsState({
    this.device,
    this.details,
    required this.isLoading,
    this.errorMessage,
  });

  DetailsState copyWith({
    BluetoothDevice? device,
    Map<String, dynamic>? details,
    bool? isLoading,
    String? errorMessage,
  }) {
    return DetailsState(
      device: device,
      details: details,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  factory DetailsState.initial() {
    return const DetailsState(isLoading: false);
  }

  // Вспомогательные геттеры
  bool get hasDetails => device != null && details != null;
  bool get hasDevice => device != null;
}

// Состояние данных носимого устройства
class WearableDataState {
  final BluetoothDevice? device;
  final WearableData? wearableData;
  final bool isLoading;
  final bool isStreaming;
  final String? errorMessage;

  const WearableDataState({
    this.device,
    this.wearableData,
    required this.isLoading,
    required this.isStreaming,
    this.errorMessage,
  });

  WearableDataState copyWith({
    BluetoothDevice? device,
    WearableData? wearableData,
    bool? isLoading,
    bool? isStreaming,
    String? errorMessage,
  }) {
    return WearableDataState(
      device: device,
      wearableData: wearableData,
      isLoading: isLoading ?? this.isLoading,
      isStreaming: isStreaming ?? this.isStreaming,
      errorMessage: errorMessage,
    );
  }

  factory WearableDataState.initial() {
    return const WearableDataState(
      isLoading: false,
      isStreaming: false,
    );
  }

  // Вспомогательные геттеры
  bool get hasData => wearableData != null;
  bool get hasDevice => device != null;
}

// Состояние ошибок (глобальные ошибки)
class ErrorState {
  final String message;
  final String? errorCode;
  final DateTime timestamp;

  ErrorState({
    required this.message,
    this.errorCode,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}

// Состояние сохраненных устройств
class SavedDevicesState {
  final List<BluetoothDevice> savedDevices;
  final BluetoothDevice? lastConnectedDevice;
  final bool isLoading;
  final String? errorMessage;

  const SavedDevicesState({
    required this.savedDevices,
    this.lastConnectedDevice,
    required this.isLoading,
    this.errorMessage,
  });

  SavedDevicesState copyWith({
    List<BluetoothDevice>? savedDevices,
    BluetoothDevice? lastConnectedDevice,
    bool? isLoading,
    String? errorMessage,
  }) {
    return SavedDevicesState(
      savedDevices: savedDevices ?? this.savedDevices,
      lastConnectedDevice: lastConnectedDevice,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  factory SavedDevicesState.initial() {
    return const SavedDevicesState(
      savedDevices: [],
      isLoading: false,
    );
  }

  // Вспомогательные геттеры
  bool get hasSavedDevices => savedDevices.isNotEmpty;
  bool get hasLastConnectedDevice => lastConnectedDevice != null;
}