import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/failure.dart';
import '../../../data/models/app_user.dart';
import '../../../data/repositories/auth_repository.dart';

part 'auth_state.dart';


class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository) : super(const AuthInitial()) {
    _subscription = _repository.user.listen((user) {
      emit(user == null ? const Unauthenticated() : Authenticated(user));
    });
  }

  final AuthRepository _repository;
  late final StreamSubscription<AppUser?> _subscription;

  Future<void> signIn(String email, String password) =>
      _submit(email, password, _repository.signInWithEmail);

  Future<void> signUp(String email, String password, String name) => _submit(
        email,
        password,
        (e, p) => _repository.signUpWithEmail(e, p, name.trim()),
      );

  Future<void> signOut() => _repository.signOut();

  Future<void> _submit(
    String email,
    String password,
    Future<void> Function(String, String) action,
  ) async {
    if (email.trim().isEmpty || password.isEmpty) {
      emit(const Unauthenticated(error: 'Enter your email and password.'));
      return;
    }
    emit(const Unauthenticated(isLoading: true));
    try {
      await action(email.trim(), password);

    } on Failure catch (e) {
      emit(Unauthenticated(error: e.message));
    }
  }

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}
