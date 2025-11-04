import 'dart:convert';
import '../../domain/entities/bluetooth_device.dart';
import '../../../sources/storage_source/storage_source.dart';

class DeviceSessionService {
  static const String _savedDevicesKey = 'saved_devices';
  static const String _lastConnectedDeviceKey = 'last_connected_device';
  static const String _connectedDevicesKey = 'connected_devices';
  
  final StorageSource _storageSource;

  DeviceSessionService(this._storageSource);

  Future<void> saveConnectedDevice(BluetoothDevice device) async {
    try {
      final deviceJson = _deviceToJson(device);
      
      await _storageSource.savePreference(_lastConnectedDeviceKey, deviceJson);
      
      await _addToSavedDevices(device);
    } catch (e) {
      throw Exception('Failed to save connected device: $e');
    }
  }

  Future<void> removeConnectedDevice(String deviceId) async {
    try {
      await _storageSource.removePreference(_lastConnectedDeviceKey);
      await _removeFromSavedDevices(deviceId);
    } catch (e) {
      throw Exception('Failed to remove connected device: $e');
    }
  }

  Future<BluetoothDevice?> getLastConnectedDevice() async {
    try {
      final deviceJson = await _storageSource.getPreference<String>(_lastConnectedDeviceKey);
      if (deviceJson == null) return null;
      
      return _deviceFromJson(deviceJson);
    } catch (e) {
      return null;
    }
  }

  Future<List<BluetoothDevice>> getSavedDevices() async {
    try {
      final devicesJson = await _storageSource.getPreference<List<String>>(_savedDevicesKey);
      if (devicesJson == null) return [];
      
      return devicesJson
          .map((json) => _deviceFromJson(json))
          .where((device) => device != null)
          .cast<BluetoothDevice>()
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> _addToSavedDevices(BluetoothDevice device) async {
    final savedDevices = await getSavedDevices();
    
    savedDevices.removeWhere((d) => d.id == device.id);
    
    savedDevices.insert(0, device);
    
    if (savedDevices.length > 10) {
      savedDevices.removeRange(10, savedDevices.length);
    }
    
    final devicesJson = savedDevices.map((d) => _deviceToJson(d)).toList();
    await _storageSource.savePreference(_savedDevicesKey, devicesJson);
  }

  Future<void> _removeFromSavedDevices(String deviceId) async {
    final savedDevices = await getSavedDevices();
    savedDevices.removeWhere((d) => d.id == deviceId);
    
    final devicesJson = savedDevices.map((d) => _deviceToJson(d)).toList();
    await _storageSource.savePreference(_savedDevicesKey, devicesJson);
  }

  Future<void> clearAllSavedDevices() async {
    try {
      await _storageSource.removePreference(_savedDevicesKey);
      await _storageSource.removePreference(_lastConnectedDeviceKey);
      await _storageSource.removePreference(_connectedDevicesKey);
    } catch (e) {
      throw Exception('Failed to clear saved devices: $e');
    }
  }

  // Методы для работы с множественными подключениями
  Future<void> saveConnectedDevices(List<BluetoothDevice> devices) async {
    try {
      final devicesJson = devices.map((d) => _deviceToJson(d)).toList();
      await _storageSource.savePreference(_connectedDevicesKey, devicesJson);
    } catch (e) {
      throw Exception('Failed to save connected devices: $e');
    }
  }

  Future<List<BluetoothDevice>> getConnectedDevices() async {
    try {
      final devicesJson = await _storageSource.getPreference<List<String>>(_connectedDevicesKey);
      if (devicesJson == null) return [];
      
      return devicesJson
          .map((json) => _deviceFromJson(json))
          .where((device) => device != null)
          .cast<BluetoothDevice>()
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> addConnectedDevice(BluetoothDevice device) async {
    try {
      final connectedDevices = await getConnectedDevices();
      
      // Удаляем если уже есть (обновляем)
      connectedDevices.removeWhere((d) => d.id == device.id);
      connectedDevices.add(device);
      
      await saveConnectedDevices(connectedDevices);
      
      // Также обновляем последнее подключенное устройство
      await saveConnectedDevice(device);
    } catch (e) {
      throw Exception('Failed to add connected device: $e');
    }
  }

  Future<void> removeConnectedDeviceFromList(String deviceId) async {
    try {
      final connectedDevices = await getConnectedDevices();
      connectedDevices.removeWhere((d) => d.id == deviceId);
      
      await saveConnectedDevices(connectedDevices);
      
      // Если это было последнее подключенное устройство, удаляем его
      final lastConnected = await getLastConnectedDevice();
      if (lastConnected?.id == deviceId) {
        await _storageSource.removePreference(_lastConnectedDeviceKey);
      }
    } catch (e) {
      throw Exception('Failed to remove connected device from list: $e');
    }
  }

  String _deviceToJson(BluetoothDevice device) {
    return jsonEncode({
      'id': device.id,
      'name': device.name,
      'localName': device.localName,
      'rssi': device.rssi,
      'isConnected': device.isConnected,
      'isConnectable': device.isConnectable,
      'lastSeen': device.lastSeen.toIso8601String(),
      'type': device.type,
      'serviceData': device.serviceData,
      'serviceUuids': device.serviceUuids,
    });
  }

  BluetoothDevice? _deviceFromJson(String json) {
    try {
      final map = jsonDecode(json) as Map<String, dynamic>;
      return BluetoothDevice(
        id: map['id'] as String,
        name: map['name'] as String,
        localName: map['localName'] as String?,
        rssi: map['rssi'] as int,
        isConnected: map['isConnected'] as bool,
        isConnectable: map['isConnectable'] as bool,
        lastSeen: DateTime.parse(map['lastSeen'] as String),
        type: map['type'] as String,
        serviceData: Map<String, dynamic>.from(map['serviceData'] as Map),
        serviceUuids: List<String>.from(map['serviceUuids'] as List),
      );
    } catch (e) {
      return null;
    }
  }
}