import '../repositories/bluetooth_repository.dart';

class GetDeviceDetailsUseCase {
  final BluetoothRepository _bluetoothRepository;

  GetDeviceDetailsUseCase(this._bluetoothRepository);

  Future<Map<String, dynamic>> call(String deviceId) async {
    try {
      // Получаем основную информацию об устройстве
      final device = await _bluetoothRepository.getDeviceById(deviceId);
      if (device == null) {
        throw Exception('Device with ID $deviceId not found');
      }

      // Получаем детальную информацию
      final details = await _bluetoothRepository.getDeviceDetails(deviceId);
      
      // Объединяем данные
      return {
        'device': device,
        'details': details,
        'lastUpdated': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      throw Exception('Failed to get device details: ${e.toString()}');
    }
  }
}