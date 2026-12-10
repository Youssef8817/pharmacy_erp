import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/features/auth/data/repositories/auth_repository.dart';
import 'package:front/features/auth/data/models/auth.dart';
import 'package:front/features/catalog/data/models/branch.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _authRepository;
  final FlutterSecureStorage _storage;

  AuthCubit(this._authRepository, this._storage) : super(AuthInitial());

  Future<void> checkAuth() async {
    emit(AuthLoading());
    try {
      final token = await _storage.read(key: 'token');
      if (token != null) {
        final user = await _authRepository.getProfile();
        emit(AuthAuthenticated(user, token));
      } else {
        emit(AuthUnauthenticated());
      }
    } catch (e) {
      emit(AuthUnauthenticated());
    }
  }

  Future<void> login(LoginRequest request) async {
    emit(AuthLoading());
    try {
      final response = await _authRepository.login(request);
      await _storage.write(key: 'token', value: response.token);
      emit(AuthAuthenticated(response.user, response.token));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> register(RegisterRequest request) async {
    emit(AuthLoading());
    try {
      final response = await _authRepository.register(request);
      await _storage.write(key: 'token', value: response.token);
      emit(AuthAuthenticated(response.user, response.token));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> logout() async {
    await _authRepository.logout();
    await _storage.delete(key: 'token');
    emit(AuthUnauthenticated());
  }

  void setBranch(Branch branch) {
    if (state is AuthAuthenticated) {
      final currentState = state as AuthAuthenticated;
      emit(AuthAuthenticated(currentState.user.copyWith(branchId: branch.id, branchName: branch.name), currentState.token));
    }
  }
}