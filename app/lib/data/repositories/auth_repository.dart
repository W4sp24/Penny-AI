import '../models/app_user.dart';

abstract class AuthRepository {
  Stream<AppUser?> get user;
  Future<void> signUpWithEmail(String email, String password); // FR-01
  Future<void> signInWithEmail(String email, String password); // FR-01
  Future<void> signInWithGoogle(); // FR-02
  Future<void> sendPasswordReset(String email); // FR-03
  Future<void> setBaseCurrency(String currency); // FR-04
  Future<void> signOut();
  Future<void> deleteAccount(); // FR-05
}
