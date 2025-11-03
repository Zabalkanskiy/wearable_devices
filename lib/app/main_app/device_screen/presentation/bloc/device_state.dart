import '../../domain/entities/bluetooth_device.dart';
import '../../domain/entities/wearable_data.dart';

abstract class DeviceState {}

class DeviceInitial extends DeviceState {}

class DeviceLoading extends DeviceState {}

class DevicePermissionRequired extends DeviceState {
  final String message;

  DevicePermissionRequired(this.message);
}

class DeviceBluetoothDisabled extends DeviceState {
  final String message;

  DeviceBluetoothDisabled(this.message);
}

class DeviceScanning extends DeviceState {
  final List<BluetoothDevice> devices;
  final bool isScanning;

  DeviceScanning({
    required this.devices,
    required this.isScanning,
  });
}

class DeviceConnecting extends DeviceState {
  final String deviceId;

  DeviceConnecting(this.deviceId);
}

class DeviceConnected extends DeviceState {
  final BluetoothDevice device;

  DeviceConnected(this.device);
}

class DeviceDisconnected extends DeviceState {
  final String deviceId;

  DeviceDisconnected(this.deviceId);
}

class DeviceDetailsLoaded extends DeviceState {
  final BluetoothDevice device;
  final Map<String, dynamic> details;

  DeviceDetailsLoaded({
    required this.device,
    required this.details,
  });
}

class WearableDataLoaded extends DeviceState {
  final BluetoothDevice device;
  final WearableData wearableData;

  WearableDataLoaded({
    required this.device,
    required this.wearableData,
  });
}

class DeviceError extends DeviceState {
  final String message;
  final String? errorCode;

  DeviceError(this.message, {this.errorCode});
}