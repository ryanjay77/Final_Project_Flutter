import 'package:cloud_firestore/cloud_firestore.dart';

/// Base application exception for domain and storage failures.
abstract class AppException implements Exception {
  final String message;

  const AppException(this.message);

  @override
  String toString() => message;
}

/// Thrown when recipe input fails validation rules before persistence.
class RecipeValidationException extends AppException {
  const RecipeValidationException(super.message);
}

/// Thrown when a Cloud Firestore operation fails.
class FirestoreStorageException extends AppException {
  final String? code;
  final Object? cause;

  const FirestoreStorageException(
    super.message, {
    this.code,
    this.cause,
  });

  /// Maps a [FirebaseException] into a user-friendly [FirestoreStorageException].
  factory FirestoreStorageException.fromFirebaseException(FirebaseException e) {
    final mappedMessage = switch (e.code) {
      'permission-denied' =>
        'Permission denied by Cloud Firestore. Please verify your Firestore Security Rules.',
      'unavailable' =>
        'Cloud Firestore is temporarily unavailable. Check your internet connection and try again.',
      'not-found' =>
        'This recipe could not be found in Cloud Firestore. It may have been deleted.',
      'deadline-exceeded' =>
        'The Cloud Firestore request timed out. Please try again.',
      'cancelled' => 'The Cloud Firestore operation was cancelled.',
      'already-exists' => 'A recipe with this ID already exists in Cloud Firestore.',
      'invalid-argument' =>
        'Invalid recipe data was rejected by Cloud Firestore.',
      'failed-precondition' =>
        'Cloud Firestore query requires an index or precondition that is not met.',
      'unauthenticated' =>
        'Authentication is required to access Cloud Firestore.',
      _ =>
        'Cloud Firestore error (${e.code}): ${e.message ?? "An unexpected error occurred."}',
    };

    return FirestoreStorageException(
      mappedMessage,
      code: e.code,
      cause: e,
    );
  }
}

/// Thrown when Firebase Authentication fails.
class AppAuthException extends AppException {
  final String? code;
  final Object? cause;

  const AppAuthException(
    super.message, {
    this.code,
    this.cause,
  });

  /// Maps a [FirebaseException] (including FirebaseAuthException) to a readable message.
  factory AppAuthException.fromFirebaseException(FirebaseException e) {
    final mappedMessage = switch (e.code) {
      'invalid-email' => 'Please enter a valid email address.',
      'user-disabled' => 'This account has been disabled.',
      'user-not-found' => 'No account found with that email address.',
      'wrong-password' ||
      'invalid-credential' =>
        'Incorrect email or password. Please try again.',
      'email-already-in-use' =>
        'An account already exists with that email address.',
      'weak-password' =>
        'Password is too weak. Please use at least 6 characters.',
      'operation-not-allowed' =>
        'Email/password sign-in is not enabled in Firebase Authentication yet.',
      'too-many-requests' =>
        'Too many attempts. Please wait a moment and try again.',
      'network-request-failed' =>
        'Network error. Check your internet connection and try again.',
      _ => e.message ?? 'Authentication failed (${e.code}).',
    };

    return AppAuthException(
      mappedMessage,
      code: e.code,
      cause: e,
    );
  }
}
