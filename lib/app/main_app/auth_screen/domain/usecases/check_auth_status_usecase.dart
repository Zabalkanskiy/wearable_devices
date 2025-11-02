import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class CheckAuthStatusUseCase {
  final AuthRepository _authRepository;

  CheckAuthStatusUseCase(this._authRepository);

  Future<User?> call() async {
    final isAuthenticated = await _authRepository.isAuthenticated();
    if (isAuthenticated) {
      return await _authRepository.getCurrentUser();
    }
    return null;
  }
}