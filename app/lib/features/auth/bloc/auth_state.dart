part of 'auth_bloc.dart';

/// [unknown] until the repository's user stream emits for the first time.
/// The router can show a splash while the status is unknown, then redirect.
enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.isSubmitting = false,
    this.errorMessage,
  });

  final AuthStatus status;
  final AppUser? user;
  final bool isSubmitting;
  final String? errorMessage;

  /// Keeps [status] and [user]. [errorMessage] is replaced as given, so
  /// calling copyWith without it clears the error.
  AuthState copyWith({bool? isSubmitting, String? errorMessage}) {
    return AuthState(
      status: status,
      user: user,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, user, isSubmitting, errorMessage];
}
