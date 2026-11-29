import 'dart:async';

import 'package:app/core/theme/app_theme.dart';
import 'package:app/data/models/app_user.dart';
import 'package:app/data/repositories/auth_repository.dart';
import 'package:app/features/auth/cubit/auth_cubit.dart';
import 'package:app/features/auth/screens/auth_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  testWidgets('login screen offers Sign up and Log in', (tester) async {
    final repo = MockAuthRepository();
    final users = StreamController<AppUser?>();
    addTearDown(users.close);
    when(() => repo.user).thenAnswer((_) => users.stream);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: BlocProvider(
          create: (_) => AuthCubit(repo),
          child: const AuthScreen(),
        ),
      ),
    );
    users.add(null);
    await tester.pump();

    expect(find.text('Sign up'), findsWidgets);
    expect(find.text('Log in'), findsWidgets);
  });
}
