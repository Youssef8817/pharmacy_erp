import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front/core/exceptions/app_exceptions.dart';
import 'package:front/core/json_helpers.dart';
import 'package:front/core/token_storage.dart';
import 'package:front/features/auth/data/models/auth.dart';
import 'package:front/features/auth/data/repositories/auth_repository.dart';
import 'package:front/features/catalog/data/models/branch.dart';

import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _authRepository;
  final TokenStorage _tokenStorage;

  AuthCubit(this._authRepository, this._tokenStorage)
    : super(const AuthInitial());

  Future<void> checkAuth() async {
    if (isClosed) return;
    emit(const AuthLoading());
    final token = await _tokenStorage.readAccessToken();
    if (token == null) {
      if (!isClosed) emit(const AuthUnauthenticated());
      return;
    }
    try {
      final user = await _authRepository.getProfile();
      await _cacheUser(user);
      if (!isClosed) emit(AuthAuthenticated(user));
    } on AuthException {
      await _tokenStorage.clear();
      if (!isClosed) emit(const AuthUnauthenticated());
    } on NetworkException {
      // Offline with a stored token: restore the cached profile so the
      // cashier can keep working; the next online call will revalidate.
      final cached = await _readCachedUser();
      if (isClosed) return;
      if (cached != null) {
        emit(AuthAuthenticated(cached));
      } else {
        emit(const AuthUnauthenticated());
      }
    } catch (e) {
      if (e is ApiException && e.isUnauthorized) {
        await _tokenStorage.clear();
        if (!isClosed) emit(const AuthUnauthenticated());
        return;
      }
      if (!isClosed) emit(AuthError(userMessageOf(e)));
    }
  }

  Future<void> login(LoginRequest request) async {
    if (isClosed) return;
    emit(const AuthLoading());
    try {
      final response = await _authRepository.login(request);
      await _tokenStorage.writeAccessToken(response.token);
      await _cacheUser(response.user);
      if (!isClosed) emit(AuthAuthenticated(response.user));
    } catch (e) {
      if (!isClosed) emit(AuthError(userMessageOf(e)));
    }
  }

  Future<void> register(RegisterRequest request) async {
    if (isClosed) return;
    emit(const AuthLoading());
    try {
      final response = await _authRepository.register(request);
      await _tokenStorage.writeAccessToken(response.token);
      await _cacheUser(response.user);
      if (!isClosed) emit(AuthAuthenticated(response.user));
    } catch (e) {
      if (!isClosed) emit(AuthError(userMessageOf(e)));
    }
  }

  Future<void> resetPassword(String email) async {
    if (isClosed) return;
    emit(const AuthLoading());
    try {
      await _authRepository.resetPassword(email);
      if (!isClosed) emit(const AuthInitial());
    } catch (e) {
      if (!isClosed) emit(AuthError(userMessageOf(e)));
    }
  }

  Future<void> logout() async {
    try {
      await _authRepository.logout();
    } catch (_) {
      // Server-side revocation failure must never strand the local session.
    } finally {
      await _tokenStorage.clear();
      if (!isClosed) emit(const AuthUnauthenticated());
    }
  }

  /// Called by ApiClient after a server 401 cleared the stored token.
  void handleSessionExpired() {
    if (isClosed) return;
    if (state is AuthAuthenticated) {
      emit(const AuthUnauthenticated());
    }
  }

  void setBranch(Branch branch) {
    final current = state;
    if (current is AuthAuthenticated && !isClosed) {
      emit(
        AuthAuthenticated(
          current.user.copyWith(
            branchId: branch.id,
            branchName: branch.name,
            pharmacyId: branch.pharmacyId,
          ),
        ),
      );
    }
  }

  Future<void> _cacheUser(User user) async {
    await _tokenStorage.writeCachedUserJson(jsonEncode(user.toJson()));
  }

  Future<User?> _readCachedUser() async {
    final raw = await _tokenStorage.readCachedUserJson();
    if (raw == null) return null;
    try {
      return User.fromJson(asMap(jsonDecode(raw)));
    } catch (_) {
      return null;
    }
  }
}
