import '../../../sources/bluetooth_source/bluetooth_source.dart';
import '../../../sources/mock_device_source/mock_device_source.dart';
import '../../domain/entities/bluetooth_device.dart';
import '../../domain/entities/wearable_data.dart';
import '../../domain/repositories/bluetooth_repository.dart';

class BluetoothRepositoryImpl implements BluetoothRepository {
  final BluetoothSource _bluetoothSource;
  final MockDeviceSource _mockDeviceSource;

  BluetoothRepositoryImpl(this._bluetoothSource, this._mockDeviceSource);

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
  }) async* {
    // Получаем mock устройства
    final mockDevices = _mockDeviceSource.getMockDevices();
    
    // Получаем реальные устройства
    await for (final realDevices in _bluetoothSource.scanForDevices(
      timeout: timeout,
      withServices: withServices,
    )) {
      // Объединяем mock устройства (сверху) с реальными
      yield [...mockDevices, ...realDevices];
    }
  }

  @override
  Future<void> stopScanning() async {
    await _bluetoothSource.stopScanning();
  }

  @override
  Future<bool> connectToDevice(String deviceId) async {
    if (isMockDevice(deviceId)) {
      return await _mockDeviceSource.connectToMockDevice(deviceId);
    } else {
      return await _bluetoothSource.connectToDevice(deviceId);
    }
  }

  @override
  Future<bool> disconnectFromDevice(String deviceId) async {
    if (isMockDevice(deviceId)) {
      return await _mockDeviceSource.disconnectFromMockDevice(deviceId);
    } else {
      return await _bluetoothSource.disconnectFromDevice(deviceId);
    }
  }

  @override
  Future<BluetoothDevice?> getDeviceById(String deviceId) async {
    if (isMockDevice(deviceId)) {
      final mockDevices = _mockDeviceSource.getMockDevices();
      try {
        return mockDevices.firstWhere(
          (device) => device.id == deviceId,
        );
      } catch (e) {
        return null; // Устройство не найдено
      }
    } else {
      return await _bluetoothSource.getDeviceById(deviceId);
    }
  }

  @override
  Future<List<BluetoothDevice>> getConnectedDevices() async {
    final mockDevices = _mockDeviceSource.getMockDevices()
        .where((device) => device.isConnected)
        .toList();
    
    final realDevices = await _bluetoothSource.getConnectedDevices();
    
    return [...mockDevices, ...realDevices];
  }

  @override
  Future<Map<String, dynamic>> getDeviceDetails(String deviceId) async {
    if (isMockDevice(deviceId)) {
      final device = await getDeviceById(deviceId);
      final wearableData = _mockDeviceSource.getDeviceData(deviceId);
      
      return {
        'device': device,
        'wearableData': wearableData,
        'isMock': true,
        'services': [
          {
            'uuid': '180D',
            'name': 'Heart Rate Service',
            'isPrimary': true,
          },
          {
            'uuid': '180F',
            'name': 'Battery Service',
            'isPrimary': true,
          },
          {
            'uuid': '181A',
            'name': 'Environmental Sensing',
            'isPrimary': false,
          },
        ],
        'connectionState': 'connected',
        'mtu': 512,
      };
    } else {
      return await _bluetoothSource.getDeviceDetails(deviceId);
    }
  }

  @override
  Future<WearableData?> getWearableData(String deviceId) async {
    if (isMockDevice(deviceId)) {
      return _mockDeviceSource.getDeviceData(deviceId);
    }
    return null; // Реальные устройства пока не поддерживают получение данных
  }

  @override
  Stream<WearableData> getWearableDataStream(String deviceId) {
    if (isMockDevice(deviceId)) {
      return _mockDeviceSource.getDeviceDataStream(deviceId);
    }
    return Stream.empty(); // Реальные устройства пока не поддерживают стрим данных
  }

  @override
  bool isMockDevice(String deviceId) {
    return deviceId.startsWith('mock_');
  }
}