import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:recipe_book_app/core/errors/app_exceptions.dart';
import 'package:recipe_book_app/core/utils/auth_validators.dart';
import 'package:recipe_book_app/features/auth/data/repositories/firebase_auth_repository.dart';

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockUserCredential extends Mock implements UserCredential {}

class MockUser extends Mock implements User {}

void main() {
  group('AuthValidators Tests', () {
    test('validates display name bounds', () {
      expect(AuthValidators.validateName(''), isNotNull);
      expect(AuthValidators.validateName('A'), isNotNull);
      expect(AuthValidators.validateName('Ryan Jay'), isNull);
    });

    test('validates email format', () {
      expect(AuthValidators.validateEmail(''), isNotNull);
      expect(AuthValidators.validateEmail('invalid-email'), isNotNull);
      expect(AuthValidators.validateEmail('ryan@example.com'), isNull);
    });

    test('validates password length and confirmation', () {
      expect(AuthValidators.validatePassword(''), isNotNull);
      expect(AuthValidators.validatePassword('12345'), isNotNull);
      expect(AuthValidators.validatePassword('123456'), isNull);

      expect(
        AuthValidators.validateConfirmPassword('different', '123456'),
        isNotNull,
      );
      expect(
        AuthValidators.validateConfirmPassword('123456', '123456'),
        isNull,
      );
    });
  });

  group('FirebaseAuthRepository Tests', () {
    late MockFirebaseAuth mockAuth;
    late FirebaseAuthRepository repository;

    setUp(() {
      mockAuth = MockFirebaseAuth();
      repository = FirebaseAuthRepository(firebaseAuth: mockAuth);
    });

    test('signInWithEmail returns mapped AppUser on success', () async {
      final mockCred = MockUserCredential();
      final mockUser = MockUser();

      when(() => mockUser.uid).thenReturn('uid-123');
      when(() => mockUser.email).thenReturn('chef@example.com');
      when(() => mockUser.displayName).thenReturn('Chef Ryan');
      when(() => mockCred.user).thenReturn(mockUser);
      when(
        () => mockAuth.signInWithEmailAndPassword(
          email: 'chef@example.com',
          password: 'password123',
        ),
      ).thenAnswer((_) async => mockCred);

      final result = await repository.signInWithEmail(
        email: ' chef@example.com ',
        password: 'password123',
      );

      expect(result.uid, 'uid-123');
      expect(result.email, 'chef@example.com');
      expect(result.displayName, 'Chef Ryan');
    });

    test('signInWithEmail maps FirebaseAuthException to AppAuthException',
        () async {
      when(
        () => mockAuth.signInWithEmailAndPassword(
          email: 'chef@example.com',
          password: 'wrong',
        ),
      ).thenThrow(FirebaseAuthException(code: 'wrong-password'));

      expect(
        () => repository.signInWithEmail(
          email: 'chef@example.com',
          password: 'wrong',
        ),
        throwsA(isA<AppAuthException>()),
      );
    });

    test('registerWithEmail creates user and updates displayName', () async {
      final mockCred = MockUserCredential();
      final mockUser = MockUser();

      when(() => mockUser.uid).thenReturn('uid-999');
      when(() => mockUser.email).thenReturn('newchef@example.com');
      when(() => mockUser.displayName).thenReturn('New Chef');
      when(() => mockUser.updateDisplayName('New Chef'))
          .thenAnswer((_) async {});
      when(() => mockUser.reload()).thenAnswer((_) async {});
      when(() => mockCred.user).thenReturn(mockUser);
      when(() => mockAuth.currentUser).thenReturn(mockUser);
      when(
        () => mockAuth.createUserWithEmailAndPassword(
          email: 'newchef@example.com',
          password: 'password123',
        ),
      ).thenAnswer((_) async => mockCred);

      final result = await repository.registerWithEmail(
        name: 'New Chef',
        email: 'newchef@example.com',
        password: 'password123',
      );

      expect(result.uid, 'uid-999');
      expect(result.displayName, 'New Chef');
      verify(() => mockUser.updateDisplayName('New Chef')).called(1);
    });

    test('signOut delegates to FirebaseAuth.signOut', () async {
      when(() => mockAuth.signOut()).thenAnswer((_) async {});

      await repository.signOut();

      verify(() => mockAuth.signOut()).called(1);
    });
  });
}
