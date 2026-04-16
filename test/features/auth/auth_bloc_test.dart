import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shop_smart/features/auth/bloc/auth_bloc.dart';
import 'package:shop_smart/features/auth/models/user_model.dart';
import 'auth_repository.dart';

void main() {
  late AuthBloc authBloc;
  late MockAuthRepository mockRepo;

  // Dummy user reused across tests
  const tUser = UserModel(
    id: '1',
    name: 'Test User',
    email: 'test@test.com',
  );

  setUp(() {
    mockRepo = MockAuthRepository();
    authBloc = AuthBloc(authRepository: mockRepo);
  });

  tearDown(() => authBloc.close());

  // ───────────────────────────────────────────
  // INITIAL STATE
  // ───────────────────────────────────────────
  group('Initial State', () {
    test('should be AuthInitial when bloc is created', () {
      expect(authBloc.state, isA<AuthInitial>());
    });
  });

  // ───────────────────────────────────────────
  // LOGIN
  // ───────────────────────────────────────────
  group('LoginPressed -', () {
    blocTest<AuthBloc, AuthState>(
      'should emit [AuthLoading, AuthAuthenticated] on successful login',
      build: () {
        when(() => mockRepo.login('test@test.com', '123456'))
            .thenAnswer((_) async => tUser);
        return authBloc;
      },
      act: (bloc) => bloc.add(
        const LoginPressed(email: 'test@test.com', password: '123456'),
      ),
      expect: () => [
        isA<AuthLoading>(),
        isA<AuthAuthenticated>(),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'should emit AuthAuthenticated with correct user data',
      build: () {
        when(() => mockRepo.login(any(), any()))
            .thenAnswer((_) async => tUser);
        return authBloc;
      },
      act: (bloc) => bloc.add(
        const LoginPressed(email: 'test@test.com', password: '123456'),
      ),
      expect: () => [
        isA<AuthLoading>(),
        isA<AuthAuthenticated>().having(
              (s) => s.user.name,
          'user name',
          'Test User',
        ),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'should emit [AuthLoading, AuthFailure] on wrong credentials',
      build: () {
        when(() => mockRepo.login(any(), any()))
            .thenThrow(Exception('Invalid email or password'));
        return authBloc;
      },
      act: (bloc) => bloc.add(
        const LoginPressed(email: 'wrong@test.com', password: 'wrong'),
      ),
      expect: () => [
        isA<AuthLoading>(),
        isA<AuthFailure>().having(
              (s) => s.message,
          'error message',
          'Invalid email or password',
        ),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'should emit [AuthLoading, AuthFailure] on network error',
      build: () {
        when(() => mockRepo.login(any(), any()))
            .thenThrow(Exception('Network error'));
        return authBloc;
      },
      act: (bloc) => bloc.add(
        const LoginPressed(email: 'test@test.com', password: '123456'),
      ),
      expect: () => [
        isA<AuthLoading>(),
        isA<AuthFailure>().having(
              (s) => s.message,
          'error message',
          'Network error',
        ),
      ],
    );

    // ✅ Verify the repository was actually called
    blocTest<AuthBloc, AuthState>(
      'should call login() on repository exactly once',
      build: () {
        when(() => mockRepo.login(any(), any()))
            .thenAnswer((_) async => tUser);
        return authBloc;
      },
      act: (bloc) => bloc.add(
        const LoginPressed(email: 'test@test.com', password: '123456'),
      ),
      verify: (_) {
        verify(() => mockRepo.login('test@test.com', '123456')).called(1);
      },
    );
  });

  // ───────────────────────────────────────────
  // REGISTER
  // ───────────────────────────────────────────
  group('RegisterPressed -', () {
    blocTest<AuthBloc, AuthState>(
      'should emit [AuthLoading, AuthAuthenticated] on successful register',
      build: () {
        when(() => mockRepo.register(any(), any(), any()))
            .thenAnswer((_) async => tUser);
        return authBloc;
      },
      act: (bloc) => bloc.add(
        const RegisterPressed(
          name: 'Test User',
          email: 'test@test.com',
          password: '123456',
        ),
      ),
      expect: () => [
        isA<AuthLoading>(),
        isA<AuthAuthenticated>(),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'should emit [AuthLoading, AuthFailure] when email is already taken',
      build: () {
        when(() => mockRepo.register(any(), any(), any()))
            .thenThrow(Exception('Email already in use'));
        return authBloc;
      },
      act: (bloc) => bloc.add(
        const RegisterPressed(
          name: 'Test User',
          email: 'taken@test.com',
          password: '123456',
        ),
      ),
      expect: () => [
        isA<AuthLoading>(),
        isA<AuthFailure>().having(
              (s) => s.message,
          'error message',
          'Email already in use',
        ),
      ],
    );

    // ✅ Verify register was called with the right arguments
    blocTest<AuthBloc, AuthState>(
      'should call register() with correct name, email, password',
      build: () {
        when(() => mockRepo.register(any(), any(), any()))
            .thenAnswer((_) async => tUser);
        return authBloc;
      },
      act: (bloc) => bloc.add(
        const RegisterPressed(
          name: 'Abbas',
          email: 'abbas@test.com',
          password: 'secret123',
        ),
      ),
      verify: (_) {
        verify(
              () => mockRepo.register('Abbas', 'abbas@test.com', 'secret123'),
        ).called(1);
      },
    );
  });

  // ───────────────────────────────────────────
  // LOGOUT
  // ───────────────────────────────────────────
  group('LogoutPressed -', () {
    blocTest<AuthBloc, AuthState>(
      'should emit [AuthUnauthenticated] when logout is pressed',
      build: () {
        when(() => mockRepo.logout()).thenAnswer((_) async {});
        return authBloc;
      },
      act: (bloc) => bloc.add(LogoutPressed()),
      expect: () => [isA<AuthUnauthenticated>()],
    );

    // ✅ Verify logout was actually called on the repository
    blocTest<AuthBloc, AuthState>(
      'should call logout() on repository exactly once',
      build: () {
        when(() => mockRepo.logout()).thenAnswer((_) async {});
        return authBloc;
      },
      act: (bloc) => bloc.add(LogoutPressed()),
      verify: (_) {
        verify(() => mockRepo.logout()).called(1);
      },
    );
  });

  // ───────────────────────────────────────────
  // FULL FLOW (Login → Logout sequence)
  // ───────────────────────────────────────────
  group('Full Auth Flow -', () {
    blocTest<AuthBloc, AuthState>(
      'login then logout should emit correct states in sequence',
      build: () {
        when(() => mockRepo.login(any(), any()))
            .thenAnswer((_) async => tUser);
        when(() => mockRepo.logout()).thenAnswer((_) async {});
        return authBloc;
      },
      act: (bloc) async {
        bloc.add(const LoginPressed(email: 'test@test.com', password: '123456'));
        await Future.delayed(const Duration(milliseconds: 50));
        bloc.add(LogoutPressed());
      },
      expect: () => [
        isA<AuthLoading>(),
        isA<AuthAuthenticated>(),
        isA<AuthUnauthenticated>(),
      ],
    );
  });
}