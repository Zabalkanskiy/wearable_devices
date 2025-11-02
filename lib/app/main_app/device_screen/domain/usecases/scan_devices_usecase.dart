import '../entities/bluetooth_device.dart';
import '../repositories/bluetooth_repository.dart';

class ScanDevicesUseCase {
  final BluetoothRepository _bluetoothRepository;

  ScanDevicesUseCase(this._bluetoothRepository);

  Stream<List<BluetoothDevice>> call({
    Duration timeout = const Duration(seconds: 30),
    bool withServices = false,
  }) async* {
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
      final enabled = await _bluetoothRepository.enableBluetooth();
      if (!enabled) {
        throw Exception('Bluetooth is not enabled');
      }
    }

    // Начинаем сканирование
    yield* _bluetoothRepository.scanForDevices(
      timeout: timeout,
      withServices: withServices,
    );
  }

  Future<void> stopScanning() async {
    await _bluetoothRepository.stopScanning();
  }
}