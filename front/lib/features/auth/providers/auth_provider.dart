import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers.dart';
import '../../../core/api_client_interface.dart';
import '../data/models/auth.dart';
import '../data/repositories/auth_repository.dart';
import '../../catalog/data/models/branch.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthState {
  final AuthStatus status;
  final User? user;
  final String? token;
  final String? errorMessage;

  const AuthState({
    required this.status,
    this.user,
    this.token,
    this.errorMessage,
  });

  const AuthState.initial() : this(status: AuthStatus.initial);
  const AuthState.loading() : this(status: AuthStatus.loading);
  const AuthState.authenticated(User user, String token) : this(
    status: AuthStatus.authenticated,
    user: user,
    token: token,
  );
  const AuthState.unauthenticated() : this(status: AuthStatus.unauthenticated);
  const AuthState.error(String message) : this(
    status: AuthStatus.error,
    errorMessage: message,
  );

  AuthState copyWith({
    AuthStatus? status,
    User? user,
    String? token,
    String? errorMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      token: token ?? this.token,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isLoading => status == AuthStatus.loading;
  bool get isError => status == AuthStatus.error;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthState &&
          runtimeType == other.runtimeType &&
          status == other.status &&
          user == other.user &&
          token == other.token &&
          errorMessage == other.errorMessage;

  @override
  int get hashCode => Object.hash(status, user, token, errorMessage);

  @override
  String toString() => 'AuthState(status: $status, user: $user, token: $token, errorMessage: $errorMessage)';
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repository;
  final ApiClientInterface _apiClient;

  AuthNotifier(this._repository, this._apiClient) : super(const AuthState.initial());

  Future<void> login(String email, String password) async {
    state = const AuthState.loading();
    try {
      final response = await _repository.login(LoginRequest(email: email, password: password));
      await _apiClient.setToken(response.token);
      state = AuthState.authenticated(response.user, response.token);
    } catch (e) {
      state = AuthState.error(e.toString());
    }
  }

  Future<void> register(RegisterRequest request) async {
    state = const AuthState.loading();
    try {
      final response = await _repository.register(request);
      await _apiClient.setToken(response.token);
      state = AuthState.authenticated(response.user, response.token);
    } catch (e) {
      state = AuthState.error(e.toString());
    }
  }

  Future<void> checkAuth() async {
    state = const AuthState.loading();
    try {
      final user = await _repository.getProfile();
      state = AuthState.authenticated(user, '');
    } catch (e) {
      state = const AuthState.unauthenticated();
    }
  }

  Future<void> logout() async {
    try {
      await _repository.logout();
    } catch (_) {}
    await _apiClient.setToken(null);
    state = const AuthState.unauthenticated();
  }

  Future<void> refreshToken() async {
    try {
      await _repository.refreshToken();
    } catch (e) {
      await logout();
    }
  }

  void setBranch(Branch branch) {
    if (state.isAuthenticated && state.user != null) {
      state = state.copyWith(user: state.user!.copyWith(branchId: branch.id, branchName: branch.name));
    }
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  final apiClient = ref.watch(apiClientProvider);
  return AuthNotifier(repository, apiClient);
});

final currentUserProvider = Provider<User?>((ref) {
  final state = ref.watch(authProvider);
  return state.isAuthenticated ? state.user : null;
});

final isAuthenticatedProvider = Provider<bool>((ref) {
  final state = ref.watch(authProvider);
  return state.isAuthenticated;
});