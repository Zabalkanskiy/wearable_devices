import '../entities/user_preferences.dart';

abstract class PreferencesRepository {
  Future<UserPreferences> getUserPreferences();
  Future<void> updateUserPreferences(UserPreferences preferences);
  Future<void> saveBiometricEnabled(bool enabled);
  Future<bool> isBiometricEnabled();
}