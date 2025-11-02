import '../repositories/bluetooth_repository.dart';

class ConnectDeviceUseCase {
  final BluetoothRepository _bluetoothRepository;

  ConnectDeviceUseCase(this._bluetoothRepository);

  Future<bool> call(String deviceId) async {
    try {
      // Проверяем разрешения
      final hasPermissions = await _bluetoothRepository.hasPermissions();
      if (!hasPermissions) {
        final granted = await _bluetoothRepository.requestPermissions();
        if (!granted) {
          throw Exception('Bluetooth permissions not granted');
        }
      }

      // Проверяем, включен ли Bluetooth
      final isEnabled = await _bluetoothRepository.isBluetoothEnabled();
      if (!isEnabled) {
        throw Exception('Bluetooth is not enabled');
      }

      // Подключаемся к устройству
      return await _bluetoothRepository.connectToDevice(deviceId);
    } catch (e) {
      throw Exception('Failed to connect to device: ${e.toString()}');
    }
  }
}