import '../mock/mock_data.dart';
import '../models/user_model.dart';

class AuthResult {
  final bool success;
  final UserModel? user;
  final String? errorMessage;
  const AuthResult({required this.success, this.user, this.errorMessage});
}

class AuthRepository {
  static const _password = 'password123';

  Future<AuthResult> login(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 800));
    if (password != _password) return const AuthResult(success: false, errorMessage: 'Email atau password salah');
    try {
      final user = MockData.users.firstWhere((u) => u.email.toLowerCase() == email.toLowerCase());
      if (!user.isActive) return const AuthResult(success: false, errorMessage: 'Akun Anda tidak aktif');
      return AuthResult(success: true, user: user);
    } catch (_) {
      return const AuthResult(success: false, errorMessage: 'Email tidak terdaftar');
    }
  }

  Future<void> logout() async => Future.delayed(const Duration(milliseconds: 300));
}
