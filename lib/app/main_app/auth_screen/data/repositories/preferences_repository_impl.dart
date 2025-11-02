import '../../domain/entities/user_preferences.dart';
import '../../domain/repositories/preferences_repository.dart';
import '../../../sources/storage_source/storage_source.dart';

class PreferencesRepositoryImpl implements PreferencesRepository {
  final StorageSource _storageSource;

  static const String _darkThemeKey = 'dark_theme';
  static const String _biometricEnabledKey = 'biometric_enabled';
  static const String _autoSyncKey = 'auto_sync';
  static const String _syncIntervalKey = 'sync_interval';

  PreferencesRepositoryImpl(this._storageSource);

  @override
  Future<UserPreferences> getUserPreferences() async {
    try {
      final darkTheme = await _storageSource.getPreference<bool>(_darkThemeKey) ?? false;
      final biometricEnabled = await _storageSource.getPreference<bool>(_biometricEnabledKey) ?? false;
      final autoSync = await _storageSource.getPreference<bool>(_autoSyncKey) ?? true;
      final syncInterval = await _storageSource.getPreference<int>(_syncIntervalKey) ?? 300;

      return UserPreferences(
        darkTheme: darkTheme,
        biometricEnabled: biometricEnabled,
        autoSync: autoSync,
        syncInterval: syncInterval,
      );
    } catch (e) {
      throw Exception('Failed to get user preferences: ${e.toString()}');
    }
  }

  @override
  Future<void> updateUserPreferences(UserPreferences preferences) async {
    try {
      await _storageSource.savePreference(_darkThemeKey, preferences.darkTheme);
      await _storageSource.savePreference(_biometricEnabledKey, preferences.biometricEnabled);
      await _storageSource.savePreference(_autoSyncKey, preferences.autoSync);
      await _storageSource.savePreference(_syncIntervalKey, preferences.syncInterval);
    } catch (e) {
      throw Exception('Failed to update user preferences: ${e.toString()}');
    }
  }

  @override
  Future<void> saveBiometricEnabled(bool enabled) async {
    try {
      await _storageSource.savePreference(_biometricEnabledKey, enabled);
    } catch (e) {
      throw Exception('Failed to save biometric setting: ${e.toString()}');
    }
  }

  @override
  Future<bool> isBiometricEnabled() async {
    try {
      return await _storageSource.getPreference<bool>(_biometricEnabledKey) ?? false;
    } catch (e) {
      return false;
    }
  }
}