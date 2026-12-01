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
