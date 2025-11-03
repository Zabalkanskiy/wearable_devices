import '../entities/bluetooth_device.dart';
import '../entities/wearable_data.dart';

abstract class BluetoothRepository {
  /// Проверяет, включен ли Bluetooth
  Future<bool> isBluetoothEnabled();
  
  /// Включает Bluetooth (если возможно)
  Future<bool> enableBluetooth();
  
  /// Запрашивает необходимые разрешения
  Future<bool> requestPermissions();
  
  /// Проверяет статус разрешений
  Future<bool> hasPermissions();
  
  /// Начинает сканирование устройств (включая mock)
  Stream<List<BluetoothDevice>> scanForDevices({
    Duration timeout = const Duration(seconds: 30),
    bool withServices = false,
  });
  
  /// Останавливает сканирование
  Future<void> stopScanning();
  
  /// Подключается к устройству (mock или real)
  Future<bool> connectToDevice(String deviceId);
  
  /// Отключается от устройства
  Future<bool> disconnectFromDevice(String deviceId);
  
  /// Получает информацию об устройстве
  Future<BluetoothDevice?> getDeviceById(String deviceId);
  
  /// Получает список подключенных устройств
  Future<List<BluetoothDevice>> getConnectedDevices();
  
  /// Получает детальную информацию об устройстве
  Future<Map<String, dynamic>> getDeviceDetails(String deviceId);
  
  /// Получает данные с носимого устройства (только для mock)
  Future<WearableData?> getWearableData(String deviceId);
  
  /// Получает поток данных с носимого устройства
  Stream<WearableData> getWearableDataStream(String deviceId);
  
  /// Проверяет, является ли устройство mock
  bool isMockDevice(String deviceId);
}