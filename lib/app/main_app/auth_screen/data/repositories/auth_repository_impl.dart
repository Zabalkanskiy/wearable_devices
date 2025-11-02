import 'dart:convert';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../../sources/auth_source/auth_source.dart';
import '../../../sources/storage_source/storage_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthSource _authSource;
  final StorageSource _storageSource;

  static const String _userKey = 'current_user';
  static const String _isAuthenticatedKey = 'is_authenticated';

  AuthRepositoryImpl(
    this._authSource,
    this._storageSource,
  );

  @override
  Future<User> loginWithEmail(String email, String password) async {
    try {
      final user = await _authSource.loginWithEmail(email, password);
      await _saveUserSession(user);
      return user;
    } catch (e) {
      throw Exception('Login failed: ${e.toString()}');
    }
  }

  @override
  Future<User> registerUser(String email, String password, String name) async {
    try {
      final user = await _authSource.registerUser(email, password, name);
      await _saveUserSession(user);
      return user;
    } catch (e) {
      throw Exception('Registration failed: ${e.toString()}');
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _authSource.logout();
      await _clearUserSession();
    } catch (e) {
      throw Exception('Logout failed: ${e.toString()}');
    }
  }

  @override
  Future<bool> isAuthenticated() async {
    try {
      final isAuth = await _storageSource.getSecurely(_isAuthenticatedKey);
      return isAuth == 'true';
    } catch (e) {
      return false;
    }
  }

  @override
  Future<User?> getCurrentUser() async {
    try {
      final userJson = await _storageSource.getSecurely(_userKey);
      if (userJson != null) {
        final userMap = jsonDecode(userJson) as Map<String, dynamic>;
        return User(
          id: userMap['id'] as String,
          email: userMap['email'] as String,
          name: userMap['name'] as String,
          lastLogin: DateTime.parse(userMap['lastLogin'] as String),
          biometricEnabled: userMap['biometricEnabled'] as bool,
        );
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> saveUser(User user) async {
    try {
      await _saveUserSession(user);
    } catch (e) {
      throw Exception('Failed to save user: ${e.toString()}');
    }
  }

  Future<void> _saveUserSession(User user) async {
    final userMap = {
      'id': user.id,
      'email': user.email,
      'name': user.name,
      'lastLogin': user.lastLogin.toIso8601String(),
      'biometricEnabled': user.biometricEnabled,
    };
    
    await _storageSource.saveSecurely(_userKey, jsonEncode(userMap));
    await _storageSource.saveSecurely(_isAuthenticatedKey, 'true');
  }

  Future<void> _clearUserSession() async {
    await _storageSource.deleteSecurely(_userKey);
    await _storageSource.deleteSecurely(_isAuthenticatedKey);
  }
}