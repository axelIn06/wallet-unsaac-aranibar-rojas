import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wallet_unsaac/features/auth/domain/auth_failure.dart';
import 'package:wallet_unsaac/features/auth/domain/auth_repository.dart';
import 'package:wallet_unsaac/features/auth/domain/auth_user.dart';
import 'package:wallet_unsaac/features/auth/presentation/auth_bloc.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

const AuthUser _user = AuthUser(
  'uid-001',
  'estudiante@unsaac.edu.pe',
  'Estudiante UNSAAC',
);

void main() {
  late _MockAuthRepository repository;

  setUp(() {
    repository = _MockAuthRepository();
  });

  blocTest<AuthBloc, AuthState>(
    'inicia sesión con el repositorio simulado',
    build: () {
      AuthUser? signedIn;
      when(() => repository.currentUser).thenAnswer((_) => signedIn);
      when(() => repository.signIn(any(), any())).thenAnswer((_) async {
        signedIn = _user;
        return _user;
      });
      return AuthBloc(repository);
    },
    act: (bloc) => bloc.add(
      const AuthLoginRequested('estudiante@unsaac.edu.pe', 'wallet123'),
    ),
    expect: () => [const AuthLoading(), const AuthAuthenticated(_user)],
    verify: (_) {
      verify(
        () => repository.signIn('estudiante@unsaac.edu.pe', 'wallet123'),
      ).called(1);
    },
  );

  blocTest<AuthBloc, AuthState>(
    'emite error ante fallo simulado de credenciales',
    build: () {
      when(() => repository.currentUser).thenReturn(null);
      when(() => repository.signIn(any(), any())).thenThrow(
        const AuthException(AuthFailureReason.invalidCredentials),
      );
      return AuthBloc(repository);
    },
    act: (bloc) => bloc.add(
      const AuthLoginRequested('estudiante@unsaac.edu.pe', 'incorrecta'),
    ),
    expect: () => [
      const AuthLoading(),
      AuthUnauthenticated(AuthFailureReason.invalidCredentials.message),
    ],
    verify: (_) {
      verify(
        () => repository.signIn('estudiante@unsaac.edu.pe', 'incorrecta'),
      ).called(1);
    },
  );

  blocTest<AuthBloc, AuthState>(
    'observa la sesión restaurada desde el stream simulado',
    build: () {
      when(
        () => repository.authStateChanges(),
      ).thenAnswer((_) => Stream<AuthUser?>.value(_user));
      return AuthBloc(repository);
    },
    act: (bloc) => bloc.add(const AuthStarted()),
    expect: () => [const AuthLoading(), const AuthAuthenticated(_user)],
    verify: (_) => verify(() => repository.authStateChanges()).called(1),
  );

  blocTest<AuthBloc, AuthState>(
    'cierra sesión con el repositorio simulado',
    build: () {
      AuthUser? current = _user;
      when(() => repository.currentUser).thenAnswer((_) => current);
      when(() => repository.signOut()).thenAnswer((_) async {
        current = null;
      });
      return AuthBloc(repository);
    },
    seed: () => const AuthAuthenticated(_user),
    act: (bloc) => bloc.add(const AuthLogoutRequested()),
    expect: () => [
      const AuthLoading(),
      const AuthUnauthenticated(AuthBloc.signedOut),
    ],
    verify: (_) => verify(() => repository.signOut()).called(1),
  );
}
