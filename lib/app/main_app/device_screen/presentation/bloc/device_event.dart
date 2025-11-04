import 'package:wearable_devices/app/main_app/device_screen/domain/entities/bluetooth_device.dart';

abstract class DeviceEvent {}

class StartScanningDevices extends DeviceEvent {
  final Duration timeout;
  final bool withServices;

  StartScanningDevices({
    this.timeout = const Duration(seconds: 30),
    this.withServices = false,
  });
}

class StopScanningDevices extends DeviceEvent {}

class ConnectToDevice extends DeviceEvent {
  final String deviceId;

  ConnectToDevice(this.deviceId);
}

class DisconnectFromDevice extends DeviceEvent {
  final String deviceId;

  DisconnectFromDevice(this.deviceId);
}

class LoadDeviceDetails extends DeviceEvent {
  final String deviceId;

  LoadDeviceDetails(this.deviceId);
}

class LoadWearableData extends DeviceEvent {
  final String deviceId;
  final bool startStreaming;

  LoadWearableData(this.deviceId, {this.startStreaming = false});
}

class RefreshConnectedDevices extends DeviceEvent {}

class RequestBluetoothPermissions extends DeviceEvent {}

class LoadSavedDevices extends DeviceEvent {}

class SaveDeviceSession extends DeviceEvent {
  final BluetoothDevice device;

  SaveDeviceSession(this.device);
}

class RemoveDeviceSession extends DeviceEvent {
  final String deviceId;

  RemoveDeviceSession(this.deviceId);
}

class AutoConnectToSavedDevices extends DeviceEvent {}