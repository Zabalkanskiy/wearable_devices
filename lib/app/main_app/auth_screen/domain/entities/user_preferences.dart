class UserPreferences {
  final bool darkTheme;
  final bool biometricEnabled;
  final bool autoSync;
  final int syncInterval;

  const UserPreferences({
    required this.darkTheme,
    required this.biometricEnabled,
    required this.autoSync,
    required this.syncInterval,
  });

  UserPreferences copyWith({
    bool? darkTheme,
    bool? biometricEnabled,
    bool? autoSync,
    int? syncInterval,
  }) {
    return UserPreferences(
      darkTheme: darkTheme ?? this.darkTheme,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      autoSync: autoSync ?? this.autoSync,
      syncInterval: syncInterval ?? this.syncInterval,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserPreferences &&
        other.darkTheme == darkTheme &&
        other.biometricEnabled == biometricEnabled &&
        other.autoSync == autoSync &&
        other.syncInterval == syncInterval;
  }

  @override
  int get hashCode {
    return darkTheme.hashCode ^
        biometricEnabled.hashCode ^
        autoSync.hashCode ^
        syncInterval.hashCode;
  }

  @override
  String toString() {
    return 'UserPreferences(darkTheme: $darkTheme, biometricEnabled: $biometricEnabled, autoSync: $autoSync, syncInterval: $syncInterval)';
  }
}