import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:recipe_book_app/core/errors/app_exceptions.dart';
import 'package:recipe_book_app/features/recipes/data/datasources/recipe_firestore_datasource.dart';
import 'package:recipe_book_app/features/recipes/data/repositories/recipe_repository_impl.dart';
import 'package:recipe_book_app/features/recipes/domain/models/ingredient.dart';
import 'package:recipe_book_app/features/recipes/domain/models/recipe.dart';
import 'package:recipe_book_app/features/recipes/domain/models/recipe_filter.dart';

class MockRecipeFirestoreDatasource extends Mock
    implements RecipeFirestoreDatasource {}

void main() {
  late MockRecipeFirestoreDatasource mockDatasource;
  late RecipeRepositoryImpl repository;

  final sampleRecipe = Recipe(
    id: 'test-123',
    title: 'Chicken Adobo',
    description: 'Savory Filipino braised chicken with soy sauce and vinegar.',
    category: RecipeCategory.dinner,
    difficulty: RecipeDifficulty.easy,
    prepTimeMinutes: 15,
    cookTimeMinutes: 35,
    servings: 4,
    imagePath: '',
    ingredients: const [
      Ingredient(name: 'Chicken thighs', quantity: '500g'),
      Ingredient(name: 'Soy sauce', quantity: '1/2 cup'),
    ],
    steps: const [
      'Marinate chicken in soy sauce and garlic for 30 minutes.',
      'Simmer with cane vinegar and bay leaves until tender.',
    ],
    isFavorite: false,
    createdAt: DateTime(2026, 1, 1),
    updatedAt: DateTime(2026, 1, 1),
  );

  setUp(() {
    mockDatasource = MockRecipeFirestoreDatasource();
    repository = RecipeRepositoryImpl(firestoreDatasource: mockDatasource);
  });

  group('RecipeRepositoryImpl (Cloud Firestore CRUD) Unit Tests', () {
    test('READ (stream): watchRecipes delegates to firestoreDatasource', () {
      const filter = RecipeFilter(category: RecipeCategory.dinner);
      when(() => mockDatasource.watchRecipes(filter: filter))
          .thenAnswer((_) => Stream.value([sampleRecipe]));

      expectLater(
        repository.watchRecipes(filter: filter),
        emits([sampleRecipe]),
      );
      verify(() => mockDatasource.watchRecipes(filter: filter)).called(1);
    });

    test('READ (one-time): getRecipes delegates to firestoreDatasource with filter',
        () async {
      const filter = RecipeFilter(category: RecipeCategory.dinner);
      when(() => mockDatasource.getRecipes(filter: filter))
          .thenAnswer((_) async => [sampleRecipe]);

      final result = await repository.getRecipes(filter: filter);

      expect(result.length, 1);
      expect(result.first.id, 'test-123');
      expect(result.first.title, 'Chicken Adobo');
      verify(() => mockDatasource.getRecipes(filter: filter)).called(1);
    });

    test('READ (by ID): getRecipeById returns recipe when found', () async {
      when(() => mockDatasource.getRecipeById('test-123'))
          .thenAnswer((_) async => sampleRecipe);

      final result = await repository.getRecipeById('test-123');

      expect(result, isNotNull);
      expect(result!.title, 'Chicken Adobo');
      verify(() => mockDatasource.getRecipeById('test-123')).called(1);
    });

    test('READ (by ID): getRecipeById returns null when not found', () async {
      when(() => mockDatasource.getRecipeById('non-existent'))
          .thenAnswer((_) async => null);

      final result = await repository.getRecipeById('non-existent');

      expect(result, isNull);
      verify(() => mockDatasource.getRecipeById('non-existent')).called(1);
    });

    test('CREATE: addRecipe delegates creation to firestoreDatasource', () async {
      when(() => mockDatasource.createRecipe(sampleRecipe))
          .thenAnswer((_) async {});

      await repository.addRecipe(sampleRecipe);

      verify(() => mockDatasource.createRecipe(sampleRecipe)).called(1);
    });

    test('CREATE: propagates RecipeValidationException on invalid input',
        () async {
      when(() => mockDatasource.createRecipe(sampleRecipe)).thenThrow(
        const RecipeValidationException('Please enter a recipe title'),
      );

      expect(
        () => repository.addRecipe(sampleRecipe),
        throwsA(isA<RecipeValidationException>()),
      );
    });

    test('UPDATE: updateRecipe delegates update to firestoreDatasource',
        () async {
      final updated = sampleRecipe.copyWith(title: 'Spicy Chicken Adobo');
      when(() => mockDatasource.updateRecipe(updated))
          .thenAnswer((_) async {});

      await repository.updateRecipe(updated);

      verify(() => mockDatasource.updateRecipe(updated)).called(1);
    });

    test('UPDATE: toggleFavorite returns updated boolean state', () async {
      when(() => mockDatasource.toggleFavorite('test-123'))
          .thenAnswer((_) async => true);

      final result = await repository.toggleFavorite('test-123');

      expect(result, true);
      verify(() => mockDatasource.toggleFavorite('test-123')).called(1);
    });

    test('DELETE: deleteRecipe delegates deletion to firestoreDatasource',
        () async {
      when(() => mockDatasource.deleteRecipe('test-123'))
          .thenAnswer((_) async {});

      await repository.deleteRecipe('test-123');

      verify(() => mockDatasource.deleteRecipe('test-123')).called(1);
    });
  });
}
