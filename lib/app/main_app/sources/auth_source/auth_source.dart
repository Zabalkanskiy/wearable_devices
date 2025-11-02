import 'dart:convert';
import 'package:crypto/crypto.dart';
import '../../auth_screen/domain/entities/user.dart';
import '../storage_source/storage_source.dart';

class AuthSource {
  static const String _mockEmail = 'test@example.com';
  static const String _mockPassword = 'password123';
  static const String _mockUserId = 'user_123';
  static const String _mockUserName = 'Test User';
  static const String _usersStorageKey = 'registered_users';

  final StorageSource _storageSource;
  
  // Кэш для быстрого доступа
  Map<String, Map<String, dynamic>> _registeredUsers = {};

  AuthSource(this._storageSource) {
    _initializeUsers();
  }

  Future<void> _initializeUsers() async {
    // Загружаем пользователей из хранилища
    await _loadUsersFromStorage();
    
    // Добавляем тестового пользователя, если его нет
    if (!_registeredUsers.containsKey(_mockEmail)) {
      _registeredUsers[_mockEmail] = {
        'password': _hashPasswordStatic(_mockPassword),
        'name': _mockUserName,
        'id': _mockUserId,
      };
      await _saveUsersToStorage();
    }
  }

  Future<void> _loadUsersFromStorage() async {
    try {
      final usersJson = await _storageSource.getSecurely(_usersStorageKey);
      if (usersJson != null) {
        final Map<String, dynamic> decoded = jsonDecode(usersJson);
        _registeredUsers = decoded.map((key, value) => 
          MapEntry(key, Map<String, dynamic>.from(value))
        );
      }
    } catch (e) {
      _registeredUsers = {};
    }
  }

  Future<void> _saveUsersToStorage() async {
    try {
      final usersJson = jsonEncode(_registeredUsers);
      await _storageSource.saveSecurely(_usersStorageKey, usersJson);
    } catch (e) {
      // Handle error silently
    }
  }

  Future<User> loginWithEmail(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 500));
    
    // Убеждаемся, что пользователи загружены
    await _loadUsersFromStorage();

    final hashedPassword = _hashPassword(password);
    final userData = _registeredUsers[email];

    if (userData != null && userData['password'] == hashedPassword) {
      return User(
        id: userData['id'],
        email: email,
        name: userData['name'],
        lastLogin: DateTime.now(),
        biometricEnabled: false,
      );
    } else {
      throw Exception('Invalid email or password');
    }
  }

  Future<User> registerUser(String email, String password, String name) async {
    await Future.delayed(const Duration(milliseconds: 700));

    // Убеждаемся, что пользователи загружены
    await _loadUsersFromStorage();

    if (_registeredUsers.containsKey(email)) {
      throw Exception('User with this email already exists');
    }

    final userId = 'user_${DateTime.now().millisecondsSinceEpoch}';
    final hashedPassword = _hashPassword(password);

    _registeredUsers[email] = {
      'password': hashedPassword,
      'name': name,
      'id': userId,
    };

    // Сохраняем в постоянное хранилище
    await _saveUsersToStorage();

    return User(
      id: userId,
      email: email,
      name: name,
      lastLogin: DateTime.now(),
      biometricEnabled: false,
    );
  }

  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 200));
  }

  Future<bool> isAuthenticated() async {
    await Future.delayed(const Duration(milliseconds: 100));
    return false;
  }

  Future<User?> getCurrentUser() async {
    await Future.delayed(const Duration(milliseconds: 100));
    return null;
  }

  Future<void> saveUser(User user) async {
    await Future.delayed(const Duration(milliseconds: 100));
  }

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  static String _hashPasswordStatic(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }
}