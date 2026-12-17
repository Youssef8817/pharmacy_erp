import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:front/core/token_storage.dart';
import 'package:front/features/auth/cubit/auth_cubit.dart';
import 'package:front/features/auth/cubit/auth_state.dart';
import 'package:front/features/auth/data/models/auth.dart';
import 'package:front/features/auth/data/repositories/auth_repository.dart';
import 'package:front/features/catalog/data/models/branch.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockTokenStorage extends Mock implements TokenStorage {}

void main() {
  group('AuthCubit', () {
    late MockAuthRepository mockAuthRepository;
    late MockTokenStorage mockTokenStorage;
    late AuthCubit authCubit;

    const testUser = User(
      id: 1,
      name: 'Test User',
      email: 'test@example.com',
      role: 'pharmacist',
      pharmacyId: 1,
      branchId: 1,
      pharmacyName: 'Test Pharmacy',
      branchName: 'Main Branch',
    );

    const testToken = 'test_token_123';
    const loginResponse = LoginResponse(token: testToken, user: testUser);

    setUpAll(() {
      registerFallbackValue(const LoginRequest(email: 'a@b.c', password: 'x'));
      registerFallbackValue(
        const RegisterRequest(
          pharmacyName: 'P',
          name: 'N',
          email: 'a@b.c',
          password: 'x',
        ),
      );
    });

    setUp(() {
      mockAuthRepository = MockAuthRepository();
      mockTokenStorage = MockTokenStorage();
      authCubit = AuthCubit(mockAuthRepository, mockTokenStorage);

      when(() => mockTokenStorage.writeAccessToken(any()))
          .thenAnswer((_) async {});
      when(() => mockTokenStorage.writeCachedUserJson(any()))
          .thenAnswer((_) async {});
      when(() => mockTokenStorage.clear()).thenAnswer((_) async {});
    });

    tearDown(() async {
      await authCubit.close();
    });

    group('checkAuth', () {
      blocTest<AuthCubit, AuthState>(
        'emits [AuthLoading, AuthAuthenticated] when token exists and profile fetch succeeds',
        build: () {
          when(() => mockTokenStorage.readAccessToken())
              .thenAnswer((_) async => testToken);
          when(() => mockAuthRepository.getProfile())
              .thenAnswer((_) async => testUser);
          return authCubit;
        },
        act: (cubit) => cubit.checkAuth(),
        expect: () => [
          isA<AuthLoading>(),
          isA<AuthAuthenticated>().having((s) => s.user, 'user', testUser),
        ],
      );

      blocTest<AuthCubit, AuthState>(
        'emits [AuthLoading, AuthUnauthenticated] when no token exists',
        build: () {
          when(() => mockTokenStorage.readAccessToken())
              .thenAnswer((_) async => null);
          return authCubit;
        },
        act: (cubit) => cubit.checkAuth(),
        expect: () => [isA<AuthLoading>(), isA<AuthUnauthenticated>()],
      );

      blocTest<AuthCubit, AuthState>(
        'emits [AuthLoading, AuthError] on unexpected profile failure',
        build: () {
          when(() => mockTokenStorage.readAccessToken())
              .thenAnswer((_) async => testToken);
          when(() => mockAuthRepository.getProfile())
              .thenThrow(Exception('boom'));
          return authCubit;
        },
        act: (cubit) => cubit.checkAuth(),
        expect: () => [isA<AuthLoading>(), isA<AuthError>()],
      );
    });

    group('login', () {
      const loginRequest = LoginRequest(
        email: 'test@example.com',
        password: 'password',
      );

      blocTest<AuthCubit, AuthState>(
        'emits [AuthLoading, AuthAuthenticated] when login succeeds',
        build: () {
          when(() => mockAuthRepository.login(any()))
              .thenAnswer((_) async => loginResponse);
          return authCubit;
        },
        act: (cubit) => cubit.login(loginRequest),
        expect: () => [
          isA<AuthLoading>(),
          isA<AuthAuthenticated>().having((s) => s.user, 'user', testUser),
        ],
      );

      blocTest<AuthCubit, AuthState>(
        'emits [AuthLoading, AuthError] when login fails',
        build: () {
          when(() => mockAuthRepository.login(any()))
              .thenThrow(Exception('Invalid credentials'));
          return authCubit;
        },
        act: (cubit) => cubit.login(loginRequest),
        expect: () => [isA<AuthLoading>(), isA<AuthError>()],
      );
    });

    group('register', () {
      const registerRequest = RegisterRequest(
        pharmacyName: 'Test Pharmacy',
        name: 'Test User',
        email: 'test@example.com',
        password: 'password',
      );

      blocTest<AuthCubit, AuthState>(
        'emits [AuthLoading, AuthAuthenticated] when register succeeds',
        build: () {
          when(() => mockAuthRepository.register(any()))
              .thenAnswer((_) async => loginResponse);
          return authCubit;
        },
        act: (cubit) => cubit.register(registerRequest),
        expect: () => [
          isA<AuthLoading>(),
          isA<AuthAuthenticated>().having((s) => s.user, 'user', testUser),
        ],
      );

      blocTest<AuthCubit, AuthState>(
        'emits [AuthLoading, AuthError] when register fails',
        build: () {
          when(() => mockAuthRepository.register(any()))
              .thenThrow(Exception('Email already exists'));
          return authCubit;
        },
        act: (cubit) => cubit.register(registerRequest),
        expect: () => [isA<AuthLoading>(), isA<AuthError>()],
      );
    });

    group('logout', () {
      blocTest<AuthCubit, AuthState>(
        'emits AuthUnauthenticated and clears storage after logout',
        build: () {
          when(() => mockAuthRepository.logout()).thenAnswer((_) async {});
          return authCubit;
        },
        seed: () => const AuthAuthenticated(testUser),
        act: (cubit) => cubit.logout(),
        expect: () => [isA<AuthUnauthenticated>()],
        verify: (_) {
          verify(() => mockTokenStorage.clear()).called(1);
        },
      );

      blocTest<AuthCubit, AuthState>(
        'still clears storage and emits AuthUnauthenticated when server logout fails',
        build: () {
          when(() => mockAuthRepository.logout())
              .thenThrow(Exception('server down'));
          return authCubit;
        },
        seed: () => const AuthAuthenticated(testUser),
        act: (cubit) => cubit.logout(),
        expect: () => [isA<AuthUnauthenticated>()],
        verify: (_) {
          verify(() => mockTokenStorage.clear()).called(1);
        },
      );
    });

    group('setBranch', () {
      const testBranch = Branch(
        id: 2,
        pharmacyId: 1,
        name: 'New Branch',
        address: 'New Address',
        phone: '123456789',
      );

      blocTest<AuthCubit, AuthState>(
        'updates user with new branch when authenticated',
        build: () => authCubit,
        seed: () => const AuthAuthenticated(testUser),
        act: (cubit) => cubit.setBranch(testBranch),
        expect: () => [
          isA<AuthAuthenticated>()
              .having((s) => s.user.branchId, 'branchId', testBranch.id)
              .having((s) => s.user.branchName, 'branchName', testBranch.name),
        ],
      );

      blocTest<AuthCubit, AuthState>(
        'does nothing when not authenticated',
        build: () => authCubit,
        seed: () => const AuthUnauthenticated(),
        act: (cubit) => cubit.setBranch(testBranch),
        expect: () => [],
      );
    });

    group('handleSessionExpired', () {
      blocTest<AuthCubit, AuthState>(
        'emits AuthUnauthenticated when authenticated',
        build: () => authCubit,
        seed: () => const AuthAuthenticated(testUser),
        act: (cubit) => cubit.handleSessionExpired(),
        expect: () => [isA<AuthUnauthenticated>()],
      );
    });
  });
}
