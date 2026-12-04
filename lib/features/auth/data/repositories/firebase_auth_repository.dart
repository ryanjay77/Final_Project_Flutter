import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/errors/app_exceptions.dart';
import '../../domain/models/app_user.dart';
import '../../domain/repositories/auth_repository.dart';

/// Firebase Authentication implementation of [AuthRepository].
class FirebaseAuthRepository implements AuthRepository {
  final FirebaseAuth firebaseAuth;

  FirebaseAuthRepository({required this.firebaseAuth});

  AppUser? _mapUser(User? user) {
    if (user == null) return null;
    return AppUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? '',
    );
  }

  @override
  Stream<AppUser?> watchAuthState() {
    return firebaseAuth.authStateChanges().map(_mapUser);
  }

  @override
  AppUser? get currentUser => _mapUser(firebaseAuth.currentUser);

  @override
  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = _mapUser(credential.user);
      if (user == null) {
        throw const AppAuthException('Sign-in failed. Please try again.');
      }
      return user;
    } on FirebaseAuthException catch (e) {
      throw AppAuthException.fromFirebaseException(e);
    } catch (e) {
      throw AppAuthException('Unable to sign in: $e', cause: e);
    }
  }

  @override
  Future<AppUser> registerWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final firebaseUser = credential.user;
      if (firebaseUser == null) {
        throw const AppAuthException('Registration failed. Please try again.');
      }

      final trimmedName = name.trim();
      if (trimmedName.isNotEmpty) {
        await firebaseUser.updateDisplayName(trimmedName);
        await firebaseUser.reload();
      }

      final refreshed = firebaseAuth.currentUser ?? firebaseUser;
      return AppUser(
        uid: refreshed.uid,
        email: refreshed.email ?? email.trim(),
        displayName: refreshed.displayName ?? trimmedName,
      );
    } on FirebaseAuthException catch (e) {
      throw AppAuthException.fromFirebaseException(e);
    } catch (e) {
      throw AppAuthException('Unable to register account: $e', cause: e);
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await firebaseAuth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AppAuthException.fromFirebaseException(e);
    } catch (e) {
      throw AppAuthException('Unable to send password reset email: $e',
          cause: e);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await firebaseAuth.signOut();
    } on FirebaseAuthException catch (e) {
      throw AppAuthException.fromFirebaseException(e);
    } catch (e) {
      throw AppAuthException('Unable to sign out: $e', cause: e);
    }
  }
}
