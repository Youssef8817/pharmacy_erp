import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../data/repositories/auth_repository.dart';
import '../../../core/providers.dart';

final authRepositoryProvider = Provider((ref) => AuthRepository(ref.watch(dioProvider)));

final authStateProvider = StateNotifierProvider<AuthNotifier, AsyncValue<String?>>((ref) {
  return AuthNotifier(ref);
});

class AuthNotifier extends StateNotifier<AsyncValue<String?>> {
  final Ref ref;
  AuthNotifier(this.ref) : super(const AsyncValue.data(null));
  Future<void> login(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      final t = await ref.read(authRepositoryProvider).login(email, password);
      await ref.read(apiClientProvider).setToken(t);
      state = AsyncValue.data(t);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
  Future<void> logout() async {
    await ref.read(apiClientProvider).setToken(null);
    state = const AsyncValue.data(null);
  }
}
