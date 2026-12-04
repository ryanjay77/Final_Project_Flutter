import '../models/app_user.dart';

/// Contract for authentication operations.
abstract class AuthRepository {
  Stream<AppUser?> watchAuthState();
  AppUser? get currentUser;

  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  });

  Future<AppUser> registerWithEmail({
    required String name,
    required String email,
    required String password,
  });

  Future<void> sendPasswordResetEmail(String email);
  Future<void> signOut();
}
