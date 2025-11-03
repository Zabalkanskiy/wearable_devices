import '../entities/bluetooth_device.dart';
import '../repositories/bluetooth_repository.dart';

class ScanDevicesUseCase {
  final BluetoothRepository _bluetoothRepository;

  ScanDevicesUseCase(this._bluetoothRepository);

  Stream<List<BluetoothDevice>> call({
    Duration timeout = const Duration(seconds: 30),
    bool withServices = false,
  }) async* {
    print('ScanDevicesUseCase: Starting scan...');
    
    // Проверяем разрешения
    print('ScanDevicesUseCase: Checking permissions...');
    final hasPermissions = await _bluetoothRepository.hasPermissions();
    if (!hasPermissions) {
      print('ScanDevicesUseCase: Requesting permissions...');
      final granted = await _bluetoothRepository.requestPermissions();
      if (!granted) {
        throw Exception('Bluetooth permissions not granted');
      }
    }
    print('ScanDevicesUseCase: Permissions OK');

    // Проверяем, включен ли Bluetooth
    print('ScanDevicesUseCase: Checking Bluetooth state...');
    final isEnabled = await _bluetoothRepository.isBluetoothEnabled();
    if (!isEnabled) {
      print('ScanDevicesUseCase: Enabling Bluetooth...');
      final enabled = await _bluetoothRepository.enableBluetooth();
      if (!enabled) {
        throw Exception('Bluetooth is not enabled');
      }
    }
    print('ScanDevicesUseCase: Bluetooth enabled');

    // Начинаем сканирование
    print('ScanDevicesUseCase: Starting device scan...');
    yield* _bluetoothRepository.scanForDevices(
      timeout: timeout,
      withServices: withServices,
    );
  }

  Future<void> stopScanning() async {
    await _bluetoothRepository.stopScanning();
  }
}