import '../../../sources/bluetooth_source/bluetooth_source.dart';
import '../../domain/entities/bluetooth_device.dart';
import '../../domain/repositories/bluetooth_repository.dart';

class BluetoothRepositoryImpl implements BluetoothRepository {
  final BluetoothSource _bluetoothSource;

  BluetoothRepositoryImpl(this._bluetoothSource);

  @override
  Future<bool> isBluetoothEnabled() async {
    return await _bluetoothSource.isBluetoothEnabled();
  }

  @override
  Future<bool> enableBluetooth() async {
    return await _bluetoothSource.enableBluetooth();
  }

  @override
  Future<bool> requestPermissions() async {
    return await _bluetoothSource.requestPermissions();
  }

  @override
  Future<bool> hasPermissions() async {
    return await _bluetoothSource.hasPermissions();
  }

  @override
  Stream<List<BluetoothDevice>> scanForDevices({
    Duration timeout = const Duration(seconds: 30),
    bool withServices = false,
  }) {
    return _bluetoothSource.scanForDevices(
      timeout: timeout,
      withServices: withServices,
    );
  }

  @override
  Future<void> stopScanning() async {
    await _bluetoothSource.stopScanning();
  }

  @override
  Future<bool> connectToDevice(String deviceId) async {
    return await _bluetoothSource.connectToDevice(deviceId);
  }

  @override
  Future<bool> disconnectFromDevice(String deviceId) async {
    return await _bluetoothSource.disconnectFromDevice(deviceId);
  }

  @override
  Future<BluetoothDevice?> getDeviceById(String deviceId) async {
    return await _bluetoothSource.getDeviceById(deviceId);
  }

  @override
  Future<List<BluetoothDevice>> getConnectedDevices() async {
    return await _bluetoothSource.getConnectedDevices();
  }

  @override
  Future<Map<String, dynamic>> getDeviceDetails(String deviceId) async {
    return await _bluetoothSource.getDeviceDetails(deviceId);
  }
}