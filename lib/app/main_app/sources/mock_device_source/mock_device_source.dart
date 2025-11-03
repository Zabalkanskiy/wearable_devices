import 'dart:async';
import 'dart:math';
import '../../device_screen/domain/entities/bluetooth_device.dart';
import '../../device_screen/domain/entities/wearable_data.dart';

class MockDeviceSource {
  static const List<Map<String, dynamic>> _mockDevices = [
    {
      'id': 'mock_miband6',
      'name': 'Mi Band 6',
      'type': 'Fitness Band',
      'brand': 'Xiaomi',
      'rssi': -45,
    },
    {
      'id': 'mock_applewatch',
      'name': 'Apple Watch Series 9',
      'type': 'Smartwatch',
      'brand': 'Apple',
      'rssi': -38,
    },
    {
      'id': 'mock_galaxywatch',
      'name': 'Galaxy Watch6',
      'type': 'Smartwatch',
      'brand': 'Samsung',
      'rssi': -42,
    },
  ];

  final Map<String, bool> _connectedDevices = {};
  final Map<String, WearableData> _deviceData = {};
  final Random _random = Random();
  Timer? _dataUpdateTimer;

  List<BluetoothDevice> getMockDevices() {
    return _mockDevices.map((deviceMap) {
      return BluetoothDevice(
        id: deviceMap['id'],
        name: deviceMap['name'],
        localName: deviceMap['name'],
        rssi: deviceMap['rssi'],
        isConnected: _connectedDevices[deviceMap['id']] ?? false,
        isConnectable: true,
        lastSeen: DateTime.now(),
        type: deviceMap['type'],
        serviceData: {
          'brand': deviceMap['brand'],
          'mock': true,
        },
        serviceUuids: ['180D', '180F', '181A'], // Heart Rate, Battery, Environmental
      );
    }).toList();
  }

  Future<bool> connectToMockDevice(String deviceId) async {
    await Future.delayed(const Duration(milliseconds: 800));
    
    if (_mockDevices.any((device) => device['id'] == deviceId)) {
      _connectedDevices[deviceId] = true;
      _generateInitialData(deviceId);
      _startDataSimulation(deviceId);
      return true;
    }
    return false;
  }

  Future<bool> disconnectFromMockDevice(String deviceId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    
    _connectedDevices[deviceId] = false;
    _deviceData.remove(deviceId);
    _dataUpdateTimer?.cancel();
    return true;
  }

  WearableData? getDeviceData(String deviceId) {
    // Проверяем, есть ли уже данные для этого устройства
    if (_deviceData.containsKey(deviceId)) {
      return _deviceData[deviceId];
    }
    
    // Если данных нет, но устройство существует - генерируем данные
    if (_mockDevices.any((device) => device['id'] == deviceId)) {
      _generateInitialData(deviceId);
      return _deviceData[deviceId];
    }
    
    return null;
  }

  Stream<WearableData> getDeviceDataStream(String deviceId) {
    return Stream.periodic(const Duration(seconds: 5), (_) {
      _updateDeviceData(deviceId);
      return _deviceData[deviceId];
    }).where((data) => data != null).cast<WearableData>();
  }

  void _generateInitialData(String deviceId) {
    final now = DateTime.now();
    
    final heartRate = HeartRateData(
      currentBpm: 70 + _random.nextInt(30),
      minBpm: 60 + _random.nextInt(10),
      maxBpm: 90 + _random.nextInt(40),
      averageBpm: 75 + _random.nextInt(15),
      history: _generateHeartRateHistory(),
    );

    final steps = StepsData(
      currentSteps: 2000 + _random.nextInt(8000),
      goalSteps: 10000,
      distanceKm: 1.5 + _random.nextDouble() * 6.5,
      caloriesBurned: 150 + _random.nextInt(400),
      history: _generateStepsHistory(),
    );

    final battery = BatteryData(
      percentage: 20 + _random.nextInt(80),
      isCharging: _random.nextBool(),
      estimatedTimeLeft: Duration(hours: 1 + _random.nextInt(48)),
      lastCharged: now.subtract(Duration(hours: _random.nextInt(72))),
    );

    final sleep = SleepData(
      totalSleep: Duration(hours: 6 + _random.nextInt(4), minutes: _random.nextInt(60)),
      deepSleep: Duration(hours: 1 + _random.nextInt(3), minutes: _random.nextInt(60)),
      lightSleep: Duration(hours: 3 + _random.nextInt(3), minutes: _random.nextInt(60)),
      remSleep: Duration(hours: 1, minutes: _random.nextInt(60)),
      sleepScore: 60 + _random.nextInt(40),
      bedTime: DateTime(now.year, now.month, now.day - 1, 22 + _random.nextInt(3)),
      wakeTime: DateTime(now.year, now.month, now.day, 6 + _random.nextInt(3)),
    );

    _deviceData[deviceId] = WearableData(
      deviceId: deviceId,
      heartRate: heartRate,
      steps: steps,
      battery: battery,
      sleep: sleep,
      lastUpdated: now,
    );
  }

  void _startDataSimulation(String deviceId) {
    _dataUpdateTimer?.cancel();
    _dataUpdateTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      _updateDeviceData(deviceId);
    });
  }

  void _updateDeviceData(String deviceId) {
    final currentData = _deviceData[deviceId];
    if (currentData == null) return;

    // Обновляем пульс (небольшие изменения)
    final newHeartRate = HeartRateData(
      currentBpm: (currentData.heartRate!.currentBpm + _random.nextInt(10) - 5).clamp(50, 150),
      minBpm: currentData.heartRate!.minBpm,
      maxBpm: currentData.heartRate!.maxBpm,
      averageBpm: currentData.heartRate!.averageBpm,
      history: currentData.heartRate!.history,
    );

    // Обновляем шаги (постепенно увеличиваем)
    final stepIncrement = _random.nextInt(50);
    final newSteps = StepsData(
      currentSteps: currentData.steps!.currentSteps + stepIncrement,
      goalSteps: currentData.steps!.goalSteps,
      distanceKm: currentData.steps!.distanceKm + (stepIncrement * 0.0008),
      caloriesBurned: currentData.steps!.caloriesBurned + (stepIncrement ~/ 20),
      history: currentData.steps!.history,
    );

    // Обновляем батарею (медленно разряжается или заряжается)
    final batteryChange = currentData.battery!.isCharging ? 1 : -1;
    final newBatteryPercentage = (currentData.battery!.percentage + batteryChange).clamp(0, 100);
    final newBattery = BatteryData(
      percentage: newBatteryPercentage,
      isCharging: currentData.battery!.isCharging,
      estimatedTimeLeft: currentData.battery!.estimatedTimeLeft,
      lastCharged: currentData.battery!.lastCharged,
    );

    _deviceData[deviceId] = currentData.copyWith(
      heartRate: newHeartRate,
      steps: newSteps,
      battery: newBattery,
      lastUpdated: DateTime.now(),
    );
  }

  List<HeartRatePoint> _generateHeartRateHistory() {
    final history = <HeartRatePoint>[];
    final now = DateTime.now();
    
    for (int i = 23; i >= 0; i--) {
      history.add(HeartRatePoint(
        timestamp: now.subtract(Duration(hours: i)),
        bpm: 65 + _random.nextInt(35),
      ));
    }
    
    return history;
  }

  List<StepsPoint> _generateStepsHistory() {
    final history = <StepsPoint>[];
    final now = DateTime.now();
    
    for (int i = 6; i >= 0; i--) {
      history.add(StepsPoint(
        timestamp: now.subtract(Duration(days: i)),
        steps: 5000 + _random.nextInt(8000),
      ));
    }
    
    return history;
  }

  void dispose() {
    _dataUpdateTimer?.cancel();
  }
}