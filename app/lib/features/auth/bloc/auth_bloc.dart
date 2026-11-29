import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/failure.dart';
import '../../../data/models/app_user.dart';
import '../../../data/repositories/auth_repository.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._auth) : super(const AuthState()) {
    on<AuthStarted>(_onStarted);
    // TODO: pass event.name once signUpWithEmail accepts a name (it only takes
    // email and password today, so the Name field is collected but not saved).
    on<AuthSignUpRequested>(
      (event, emit) => _submit(
        emit,
        () => _auth.signUpWithEmail(event.email, event.password),
      ),
    );
    on<AuthSignInRequested>(
      (event, emit) => _submit(
        emit,
        () => _auth.signInWithEmail(event.email, event.password),
      ),
    );
    on<AuthSignOutRequested>((event, emit) => _auth.signOut());
  }

  final AuthRepository _auth;

  /// The repository's user stream is the single source of truth for the
  /// session: sign up, sign in and sign out all end up here as a new value.
  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) {
    return emit.forEach<AppUser?>(
      _auth.user,
      onData: (user) => user == null
          ? const AuthState(status: AuthStatus.unauthenticated)
          : AuthState(status: AuthStatus.authenticated, user: user),
    );
  }

  Future<void> _submit(
    Emitter<AuthState> emit,
    Future<void> Function() action,
  ) async {
    emit(state.copyWith(isSubmitting: true));
    try {
      await action();
      emit(state.copyWith(isSubmitting: false));
    } on Failure catch (e) {
      emit(state.copyWith(isSubmitting: false, errorMessage: e.message));
    } catch (_) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: 'Something went wrong. Please try again.',
        ),
      );
    }
  }
}
