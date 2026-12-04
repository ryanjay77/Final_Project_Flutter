import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/firebase_auth_repository.dart';
import '../../domain/models/app_user.dart';
import '../../domain/repositories/auth_repository.dart';

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final auth = ref.watch(firebaseAuthProvider);
  return FirebaseAuthRepository(firebaseAuth: auth);
});

/// Live stream of the signed-in Firebase user (null when browsing as guest).
final authStateProvider = StreamProvider<AppUser?>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return repository.watchAuthState();
});

/// Synchronous convenience provider for the current authenticated user.
final currentUserProvider = Provider<AppUser?>((ref) {
  final authAsync = ref.watch(authStateProvider);
  return authAsync.asData?.value ?? ref.read(authRepositoryProvider).currentUser;
});

/// Controller handling authentication actions (login, register, reset, sign out).
class AuthController {
  final Ref _ref;

  AuthController(this._ref);

  AuthRepository get _repository => _ref.read(authRepositoryProvider);

  Future<AppUser> signIn({
    required String email,
    required String password,
  }) {
    return _repository.signInWithEmail(email: email, password: password);
  }

  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  }) {
    return _repository.registerWithEmail(
      name: name,
      email: email,
      password: password,
    );
  }

  Future<void> sendPasswordReset(String email) {
    return _repository.sendPasswordResetEmail(email);
  }

  Future<void> signOut() {
    return _repository.signOut();
  }
}

final authControllerProvider = Provider<AuthController>((ref) {
  return AuthController(ref);
});
