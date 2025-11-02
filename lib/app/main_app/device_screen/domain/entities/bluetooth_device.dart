class BluetoothDevice {
  final String id;
  final String name;
  final String? localName;
  final int rssi;
  final bool isConnected;
  final bool isConnectable;
  final DateTime lastSeen;
  final String type;
  final Map<String, dynamic> serviceData;
  final List<String> serviceUuids;

  const BluetoothDevice({
    required this.id,
    required this.name,
    this.localName,
    required this.rssi,
    required this.isConnected,
    required this.isConnectable,
    required this.lastSeen,
    required this.type,
    this.serviceData = const {},
    this.serviceUuids = const [],
  });

  BluetoothDevice copyWith({
    String? id,
    String? name,
    String? localName,
    int? rssi,
    bool? isConnected,
    bool? isConnectable,
    DateTime? lastSeen,
    String? type,
    Map<String, dynamic>? serviceData,
    List<String>? serviceUuids,
  }) {
    return BluetoothDevice(
      id: id ?? this.id,
      name: name ?? this.name,
      localName: localName ?? this.localName,
      rssi: rssi ?? this.rssi,
      isConnected: isConnected ?? this.isConnected,
      isConnectable: isConnectable ?? this.isConnectable,
      lastSeen: lastSeen ?? this.lastSeen,
      type: type ?? this.type,
      serviceData: serviceData ?? this.serviceData,
      serviceUuids: serviceUuids ?? this.serviceUuids,
    );
  }

  String get displayName => localName ?? name;
  
  bool get isWearableDevice {
    // Проверяем по названию и сервисам, является ли устройство носимым
    final deviceName = displayName.toLowerCase();
    final deviceType = type.toLowerCase();
    
    // Проверяем тип устройства
    if (deviceType.contains('smartwatch') || 
        deviceType.contains('fitness') || 
        deviceType.contains('wearable') ||
        deviceType.contains('tracker')) {
      return true;
    }
    
    // Проверяем название устройства
    if (deviceName.contains('watch') ||
        deviceName.contains('band') ||
        deviceName.contains('fit') ||
        deviceName.contains('tracker') ||
        deviceName.contains('wear') ||
        deviceName.contains('miband') ||
        deviceName.contains('amazfit') ||
        deviceName.contains('garmin') ||
        deviceName.contains('fitbit') ||
        deviceName.contains('galaxy watch') ||
        deviceName.contains('apple watch')) {
      return true;
    }
    
    // Проверяем сервисы
    return serviceUuids.any((uuid) => _isWearableServiceUuid(uuid));
  }

  String get signalStrengthDescription {
    if (rssi >= -50) return 'Excellent';
    if (rssi >= -60) return 'Good';
    if (rssi >= -70) return 'Fair';
    return 'Poor';
  }

  bool _isWearableServiceUuid(String uuid) {
    // Общие UUID для носимых устройств
    const wearableUuids = [
      '180F', // Battery Service
      '1810', // Blood Pressure
      '180D', // Heart Rate
      '1816', // Cycling Speed and Cadence
      '1818', // Cycling Power
      '181A', // Environmental Sensing
      '181B', // Body Composition
      '181C', // User Data
      '181D', // Weight Scale
    ];
    return wearableUuids.contains(uuid.toUpperCase());
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BluetoothDevice &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'BluetoothDevice{id: $id, name: $name, rssi: $rssi, isConnected: $isConnected}';
  }
}