import '../models/app_user.dart';

/// Sign-up, sign-in and the current user. Throws a Failure on error.
abstract class AuthRepository {
  /// The signed-in user, or null when signed out. Emits again whenever
  /// someone signs in or out.
  Stream<AppUser?> get user;

  /// Creates the account, the users/{uid} profile and the default categories.
  Future<void> signUpWithEmail(String email, String password, String name);

  Future<void> signInWithEmail(String email, String password);

  Future<void> signOut();
}
