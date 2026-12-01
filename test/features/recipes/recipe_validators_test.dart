import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_book_app/core/errors/app_exceptions.dart';
import 'package:recipe_book_app/core/utils/recipe_validators.dart';
import 'package:recipe_book_app/features/recipes/domain/models/ingredient.dart';
import 'package:recipe_book_app/features/recipes/domain/models/recipe.dart';

void main() {
  Recipe makeValidRecipe({
    String title = 'Sinigang na Baboy',
    int servings = 4,
    List<Ingredient>? ingredients,
    List<String>? steps,
  }) {
    return Recipe(
      id: 'id-1',
      title: title,
      description: 'Sour tamarind pork soup.',
      category: RecipeCategory.dinner,
      difficulty: RecipeDifficulty.medium,
      prepTimeMinutes: 15,
      cookTimeMinutes: 45,
      servings: servings,
      imagePath: '',
      ingredients: ingredients ??
          const [Ingredient(name: 'Pork ribs', quantity: '1 kg')],
      steps: steps ?? const ['Simmer pork ribs in tamarind broth until tender.'],
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 1, 1),
    );
  }

  group('RecipeValidators Tests', () {
    test('validates title length bounds', () {
      expect(RecipeValidators.validateTitle(''), isNotNull);
      expect(RecipeValidators.validateTitle('Ab'), isNotNull);
      expect(RecipeValidators.validateTitle('Pork Adobo'), isNull);
    });

    test('validates servings bounds', () {
      expect(RecipeValidators.validateServings('0'), isNotNull);
      expect(RecipeValidators.validateServings('abc'), isNotNull);
      expect(RecipeValidators.validateServings('4'), isNull);
    });

    test('validates image URL format', () {
      expect(RecipeValidators.validateImageUrl('not-a-url'), isNotNull);
      expect(RecipeValidators.validateImageUrl('ftp://site.com/a.jpg'), isNotNull);
      expect(RecipeValidators.validateImageUrl('https://example.com/a.jpg'), isNull);
    });

    test('validateRecipe accepts valid recipe and rejects invalid ones', () {
      expect(() => RecipeValidators.validateRecipe(makeValidRecipe()), returnsNormally);

      expect(
        () => RecipeValidators.validateRecipe(makeValidRecipe(title: 'Hi')),
        throwsA(isA<RecipeValidationException>()),
      );
      expect(
        () => RecipeValidators.validateRecipe(makeValidRecipe(ingredients: const [])),
        throwsA(isA<RecipeValidationException>()),
      );
      expect(
        () => RecipeValidators.validateRecipe(makeValidRecipe(steps: const [])),
        throwsA(isA<RecipeValidationException>()),
      );
    });
  });

  group('FirestoreStorageException Tests', () {
    test('maps FirebaseException permission-denied to readable message', () {
      final ex = FirestoreStorageException.fromFirebaseException(
        FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
      );
      expect(ex.code, 'permission-denied');
      expect(ex.message, contains('Permission denied'));
    });

    test('maps FirebaseException unavailable to readable network message', () {
      final ex = FirestoreStorageException.fromFirebaseException(
        FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'),
      );
      expect(ex.code, 'unavailable');
      expect(ex.message, contains('internet connection'));
    });
  });
}
