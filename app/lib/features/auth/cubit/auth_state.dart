part of 'auth_cubit.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// Waiting for the first answer from Firebase (show a splash).
final class AuthInitial extends AuthState {
  const AuthInitial();
}

final class Authenticated extends AuthState {
  const Authenticated(this.user);

  final AppUser user;

  @override
  List<Object?> get props => [user];
}

/// Signed out. [isLoading] is true while a sign-in or sign-up is running;
/// [error] holds a message the login screen can show.
final class Unauthenticated extends AuthState {
  const Unauthenticated({this.isLoading = false, this.error});

  final bool isLoading;
  final String? error;

  @override
  List<Object?> get props => [isLoading, error];
}
