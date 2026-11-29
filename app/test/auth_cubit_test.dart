import 'dart:async';

import 'package:app/core/errors/failure.dart';
import 'package:app/data/models/app_user.dart';
import 'package:app/data/repositories/auth_repository.dart';
import 'package:app/features/auth/cubit/auth_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repo;
  late StreamController<AppUser?> users;
  const user = AppUser(uid: 'u1', email: 'maria@example.com', baseCurrency: 'PHP');

  setUp(() {
    repo = MockAuthRepository();
    users = StreamController<AppUser?>();
    when(() => repo.user).thenAnswer((_) => users.stream);
  });

  tearDown(() => users.close());

  blocTest<AuthCubit, AuthState>(
    'no user from the repository means Unauthenticated',
    build: () => AuthCubit(repo),
    act: (_) => users.add(null),
    expect: () => [const Unauthenticated()],
  );

  blocTest<AuthCubit, AuthState>(
    'a user from the repository means Authenticated',
    build: () => AuthCubit(repo),
    act: (_) => users.add(user),
    expect: () => [const Authenticated(user)],
  );

  blocTest<AuthCubit, AuthState>(
    'a Failure on sign in shows its message',
    setUp: () {
      when(() => repo.signInWithEmail(any(), any()))
          .thenThrow(const Failure('Wrong email or password.'));
    },
    build: () => AuthCubit(repo),
    act: (cubit) => cubit.signIn('maria@example.com', 'password1'),
    expect: () => [
      const Unauthenticated(isLoading: true),
      const Unauthenticated(error: 'Wrong email or password.'),
    ],
  );

  blocTest<AuthCubit, AuthState>(
    'empty fields give an error without calling the repository',
    build: () => AuthCubit(repo),
    act: (cubit) => cubit.signIn('  ', ''),
    expect: () => [
      const Unauthenticated(error: 'Enter your email and password.'),
    ],
    verify: (_) {
      verifyNever(() => repo.signInWithEmail(any(), any()));
    },
  );

  blocTest<AuthCubit, AuthState>(
    'sign up passes the trimmed email and the name to the repository',
    setUp: () {
      when(() => repo.signUpWithEmail(any(), any(), any()))
          .thenAnswer((_) async {});
    },
    build: () => AuthCubit(repo),
    act: (cubit) => cubit.signUp(' maria@example.com ', 'password1', ' Maria '),
    verify: (_) {
      verify(() => repo.signUpWithEmail('maria@example.com', 'password1', 'Maria'))
          .called(1);
    },
  );
}
