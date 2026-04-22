import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/auth/login_usecase.dart';
import '../../domain/usecases/auth/logout_usecase.dart';
import '../../domain/usecases/auth/register_usecase.dart';
import '../../domain/usecases/auth/reset_password_usecase.dart';

// Repository provider (singleton)
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(),
);

// Use case providers
final loginUseCaseProvider = Provider(
  (ref) => LoginUseCase(ref.read(authRepositoryProvider)),
);
final logoutUseCaseProvider = Provider(
  (ref) => LogoutUseCase(ref.read(authRepositoryProvider)),
);
final registerUseCaseProvider = Provider(
  (ref) => RegisterUseCase(ref.read(authRepositoryProvider)),
);
final resetPasswordUseCaseProvider = Provider(
  (ref) => ResetPasswordUseCase(ref.read(authRepositoryProvider)),
);

// Auth state
class AuthNotifier extends StateNotifier<User?> {
  final LoginUseCase _loginUseCase;
  final LogoutUseCase _logoutUseCase;
  final RegisterUseCase _registerUseCase;
  final ResetPasswordUseCase _resetPasswordUseCase;

  bool isLoading = false;
  String? errorMessage;

  AuthNotifier({
    required LoginUseCase loginUseCase,
    required LogoutUseCase logoutUseCase,
    required RegisterUseCase registerUseCase,
    required ResetPasswordUseCase resetPasswordUseCase,
  })  : _loginUseCase = loginUseCase,
        _logoutUseCase = logoutUseCase,
        _registerUseCase = registerUseCase,
        _resetPasswordUseCase = resetPasswordUseCase,
        super(null);

  Future<bool> login(String username, String password) async {
    isLoading = true;
    errorMessage = null;
    state = state; // trigger rebuild via loading flag
    try {
      final user = await _loginUseCase(username, password);
      if (user != null) {
        state = user;
        isLoading = false;
        return true;
      } else {
        errorMessage = 'Username atau password salah';
        isLoading = false;
        state = null;
        return false;
      }
    } catch (e) {
      errorMessage = 'Terjadi kesalahan, coba lagi.';
      isLoading = false;
      state = null;
      return false;
    }
  }

  Future<void> logout() async {
    await _logoutUseCase();
    state = null;
  }

  Future<bool> register(
      String name, String username, String email, String password) async {
    isLoading = true;
    state = state;
    final result = await _registerUseCase(name, username, email, password);
    isLoading = false;
    state = state;
    return result;
  }

  Future<bool> resetPassword(String email) async {
    isLoading = true;
    state = state;
    final result = await _resetPasswordUseCase(email);
    isLoading = false;
    state = state;
    return result;
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, User?>(
  (ref) => AuthNotifier(
    loginUseCase: ref.read(loginUseCaseProvider),
    logoutUseCase: ref.read(logoutUseCaseProvider),
    registerUseCase: ref.read(registerUseCaseProvider),
    resetPasswordUseCase: ref.read(resetPasswordUseCaseProvider),
  ),
);
