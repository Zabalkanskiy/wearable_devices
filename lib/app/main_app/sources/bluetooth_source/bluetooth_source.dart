import 'dart:async';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../device_screen/domain/entities/bluetooth_device.dart' as domain;

class BluetoothSource {
  StreamSubscription<List<ScanResult>>? _scanSubscription;
  final Map<String, domain.BluetoothDevice> _discoveredDevices = {};
  final StreamController<List<domain.BluetoothDevice>> _devicesController = 
      StreamController<List<domain.BluetoothDevice>>.broadcast();

  Future<bool> isBluetoothEnabled() async {
    try {
      final adapterState = await FlutterBluePlus.adapterState.first;
      return adapterState == BluetoothAdapterState.on;
    } catch (e) {
      return false;
    }
  }

  Future<bool> enableBluetooth() async {
    try {
      final adapterState = await FlutterBluePlus.adapterState.first;
      if (adapterState == BluetoothAdapterState.on) {
        return true;
      }
      
      // На Android можем попробовать включить
      await FlutterBluePlus.turnOn();
      
      // Ждем немного и проверяем снова
      await Future.delayed(const Duration(seconds: 2));
      final newState = await FlutterBluePlus.adapterState.first;
      return newState == BluetoothAdapterState.on;
    } catch (e) {
      return false;
    }
  }

  Future<bool> requestPermissions() async {
    try {
      // Запрашиваем разрешения для Bluetooth и местоположения
      final permissions = [
        Permission.bluetooth,
        Permission.bluetoothScan,
        Permission.bluetoothConnect,
        Permission.bluetoothAdvertise,
        Permission.location,
        Permission.locationWhenInUse,
      ];

      final statuses = await permissions.request();
      
      // Проверяем, что основные разрешения получены
      return statuses[Permission.bluetooth]?.isGranted == true ||
             statuses[Permission.bluetoothScan]?.isGranted == true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> hasPermissions() async {
    try {
      final bluetooth = await Permission.bluetooth.status;
      final bluetoothScan = await Permission.bluetoothScan.status;

      return bluetooth.isGranted || bluetoothScan.isGranted;
    } catch (e) {
      return false;
    }
  }

  Stream<List<domain.BluetoothDevice>> scanForDevices({
    Duration timeout = const Duration(seconds: 30),
    bool withServices = false,
  }) {
    _startScanning(timeout: timeout, withServices: withServices);
    return _devicesController.stream;
  }

  Future<void> _startScanning({
    Duration timeout = const Duration(seconds: 30),
    bool withServices = false,
  }) async {
    try {
      // Останавливаем предыдущее сканирование
      await stopScanning();
      
      // Очищаем список устройств
      _discoveredDevices.clear();
      
      // Начинаем сканирование
      await FlutterBluePlus.startScan(
        timeout: timeout,
      );

      // Подписываемся на результаты сканирования
      _scanSubscription = FlutterBluePlus.scanResults.listen(
        (results) {
          for (final result in results) {
            final device = _convertScanResultToDevice(result);
            _discoveredDevices[device.id] = device;
          }
          
          // Отправляем обновленный список
          _devicesController.add(_discoveredDevices.values.toList());
        },
        onError: (error) {
          _devicesController.addError(error);
        },
      );

      // Автоматически останавливаем сканирование по таймауту
      Timer(timeout, () async {
        await stopScanning();
      });
    } catch (e) {
      _devicesController.addError(e);
    }
  }

  Future<void> stopScanning() async {
    try {
      await _scanSubscription?.cancel();
      _scanSubscription = null;
      
      if (FlutterBluePlus.isScanningNow) {
        await FlutterBluePlus.stopScan();
      }
    } catch (e) {
      // Игнорируем ошибки при остановке сканирования
    }
  }

  Future<bool> connectToDevice(String deviceId) async {
    try {
      final bluetoothDevice = BluetoothDevice.fromId(deviceId);
      await bluetoothDevice.connect();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> disconnectFromDevice(String deviceId) async {
    try {
      final bluetoothDevice = BluetoothDevice.fromId(deviceId);
      await bluetoothDevice.disconnect();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<domain.BluetoothDevice?> getDeviceById(String deviceId) async {
    // Сначала ищем в уже найденных устройствах
    if (_discoveredDevices.containsKey(deviceId)) {
      return _discoveredDevices[deviceId];
    }
    
    // Если не найдено, пробуем создать из ID (для реальных Bluetooth устройств)
    try {
      final bluetoothDevice = BluetoothDevice.fromId(deviceId);
      
      // Создаем базовую информацию об устройстве
      final device = domain.BluetoothDevice(
        id: deviceId,
        name: bluetoothDevice.platformName.isNotEmpty 
            ? bluetoothDevice.platformName 
            : 'Unknown Device',
        rssi: 0, // RSSI недоступен для не сканированных устройств
        isConnected: false,
        isConnectable: true,
        lastSeen: DateTime.now(),
        type: 'Unknown Device',
      );
      
      // Сохраняем в кэш
      _discoveredDevices[deviceId] = device;
      
      return device;
    } catch (e) {
      return null;
    }
  }

  Future<List<domain.BluetoothDevice>> getConnectedDevices() async {
    try {
      final connectedDevices = FlutterBluePlus.connectedDevices;
      return connectedDevices.map((device) => _convertBluetoothDeviceToDevice(device)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<Map<String, dynamic>> getDeviceDetails(String deviceId) async {
    try {
      final bluetoothDevice = BluetoothDevice.fromId(deviceId);
      final services = await bluetoothDevice.discoverServices();
      
      final connectionState = await bluetoothDevice.connectionState.first;
      final mtu = await bluetoothDevice.mtu.first;
      
      final Map<String, dynamic> details = {
        'services': services.map((service) => {
          'uuid': service.uuid.toString(),
          'isPrimary': service.isPrimary,
          'characteristics': service.characteristics.map((char) => {
            'uuid': char.uuid.toString(),
            'properties': {
              'read': char.properties.read,
              'write': char.properties.write,
              'notify': char.properties.notify,
              'indicate': char.properties.indicate,
            },
          }).toList(),
        }).toList(),
        'connectionState': connectionState.toString(),
        'mtu': mtu,
      };
      
      return details;
    } catch (e) {
      return {
        'error': e.toString(),
        'services': [],
        'connectionState': 'disconnected',
      };
    }
  }

  domain.BluetoothDevice _convertScanResultToDevice(ScanResult result) {
    final deviceName = _getDeviceName(result);
    final deviceType = _getDeviceType(result);
    
    return domain.BluetoothDevice(
      id: result.device.remoteId.toString(),
      name: deviceName,
      localName: result.advertisementData.advName.isNotEmpty 
          ? result.advertisementData.advName 
          : null,
      rssi: result.rssi,
      isConnected: false,
      isConnectable: result.advertisementData.connectable,
      lastSeen: DateTime.now(),
      type: deviceType,
      serviceData: result.advertisementData.serviceData.map(
        (key, value) => MapEntry(key.toString(), value),
      ),
      serviceUuids: result.advertisementData.serviceUuids.map((uuid) => uuid.toString()).toList(),
    );
  }

  String _getDeviceName(ScanResult result) {
    // Приоритет: advName > platformName > по MAC адресу
    if (result.advertisementData.advName.isNotEmpty) {
      return result.advertisementData.advName;
    }
    
    if (result.device.platformName.isNotEmpty) {
      return result.device.platformName;
    }
    
    // Если нет имени, создаем на основе MAC адреса
    final deviceId = result.device.remoteId.toString();
    final shortId = deviceId.length > 8 
        ? deviceId.substring(deviceId.length - 8).toUpperCase()
        : deviceId.toUpperCase();
    
    return 'Device $shortId';
  }

  domain.BluetoothDevice _convertBluetoothDeviceToDevice(BluetoothDevice device) {
    return domain.BluetoothDevice(
      id: device.remoteId.toString(),
      name: device.platformName.isNotEmpty ? device.platformName : 'Unknown Device',
      rssi: 0, // RSSI не доступен для подключенных устройств
      isConnected: true,
      isConnectable: true,
      lastSeen: DateTime.now(),
      type: 'Unknown',
    );
  }

  String _getDeviceType(ScanResult result) {
    final name = result.device.platformName.toLowerCase();
    final advName = result.advertisementData.advName.toLowerCase();
    final serviceUuids = result.advertisementData.serviceUuids;
    
    // Проверяем по именам
    final fullName = '$name $advName';
    
    if (fullName.contains('watch') || fullName.contains('galaxy watch') || 
        fullName.contains('apple watch') || fullName.contains('wear')) {
      return 'Smartwatch';
    }
    
    if (fullName.contains('band') || fullName.contains('fit') || 
        fullName.contains('tracker') || fullName.contains('miband') ||
        fullName.contains('xiaomi') || fullName.contains('amazfit')) {
      return 'Fitness Band';
    }
    
    if (fullName.contains('headphone') || fullName.contains('earphone') ||
        fullName.contains('earbud') || fullName.contains('airpod') ||
        fullName.contains('headset')) {
      return 'Headphones';
    }
    
    if (fullName.contains('speaker') || fullName.contains('soundbar') ||
        fullName.contains('audio')) {
      return 'Speaker';
    }
    
    if (fullName.contains('keyboard') || fullName.contains('mouse')) {
      return 'Input Device';
    }
    
    if (fullName.contains('phone') || fullName.contains('iphone') ||
        fullName.contains('android') || fullName.contains('samsung') ||
        fullName.contains('pixel')) {
      return 'Smartphone';
    }
    
    // Проверяем по сервисам
    for (final uuid in serviceUuids) {
      final uuidStr = uuid.toString().toUpperCase();
      
      // Heart Rate Service
      if (uuidStr.contains('180D')) return 'Fitness Tracker';
      // Battery Service (часто в носимых устройствах)
      if (uuidStr.contains('180F')) return 'Wearable Device';
      // Device Information (общий сервис)
      if (uuidStr.contains('180A')) return 'Smart Device';
      // Audio services
      if (uuidStr.contains('1108') || uuidStr.contains('110B')) return 'Audio Device';
      // HID services
      if (uuidStr.contains('1812')) return 'Input Device';
    }
    
    // Если ничего не подошло, но есть имя - Smart Device
    if (name.isNotEmpty || advName.isNotEmpty) {
      return 'Smart Device';
    }
    
    return 'Unknown Device';
  }

  void dispose() {
    _scanSubscription?.cancel();
    _devicesController.close();
  }
}