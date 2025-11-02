import '../entities/user.dart';

abstract class AuthRepository {
  Future<User> loginWithEmail(String email, String password);
  Future<User> registerUser(String email, String password, String name);
  Future<void> logout();
  Future<bool> isAuthenticated();
  Future<User?> getCurrentUser();
  Future<void> saveUser(User user);
}