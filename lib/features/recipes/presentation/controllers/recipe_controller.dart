import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/database_seeder.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../data/datasources/recipe_firestore_datasource.dart';
import '../../data/repositories/recipe_repository_impl.dart';
import '../../domain/models/recipe.dart';
import '../../domain/models/recipe_filter.dart';
import '../../domain/repositories/recipe_repository.dart';
import 'recipe_filter_controller.dart';

// --- Dependency Injection Providers ---

final firebaseFirestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

final recipeFirestoreDatasourceProvider =
    Provider<RecipeFirestoreDatasource>((ref) {
  final firestore = ref.watch(firebaseFirestoreProvider);
  return RecipeFirestoreDatasource(firestore: firestore);
});

final recipeRepositoryProvider = Provider<RecipeRepository>((ref) {
  final firestoreDatasource = ref.watch(recipeFirestoreDatasourceProvider);
  return RecipeRepositoryImpl(firestoreDatasource: firestoreDatasource);
});

// --- State Providers (Real-Time Cloud Firestore Streams) ---

const _firestoreSeededKey = 'firestore_recipes_seeded_v1';

/// Streams the list of recipes from Cloud Firestore reactively based on active filters.
final recipeListProvider = StreamProvider.autoDispose<List<Recipe>>((ref) async* {
  final repository = ref.watch(recipeRepositoryProvider);
  final filter = ref.watch(recipeFilterProvider);
  final prefs = ref.watch(sharedPreferencesProvider);

  // Seed default Filipino recipes once into Cloud Firestore if collection is empty
  if (prefs.getBool(_firestoreSeededKey) != true) {
    await repository.seedInitialRecipesIfEmpty(DatabaseSeeder.getInitialRecipes());
    await prefs.setBool(_firestoreSeededKey, true);
  }

  yield* repository.watchRecipes(filter: filter);
});

/// Streams only favorite recipes from Cloud Firestore for the Favorites tab.
final favoriteRecipesProvider =
    StreamProvider.autoDispose<List<Recipe>>((ref) async* {
  final repository = ref.watch(recipeRepositoryProvider);
  yield* repository.watchRecipes(
    filter: const RecipeFilter(onlyFavorites: true),
  );
});

/// Streams a single recipe document by its ID in real time.
final recipeDetailProvider =
    StreamProvider.autoDispose.family<Recipe?, String>((ref, id) async* {
  final repository = ref.watch(recipeRepositoryProvider);
  yield* repository.watchRecipeById(id);
});

/// Controller handling Recipe CRUD mutations against Cloud Firestore.
class RecipeMutationController {
  final Ref _ref;

  RecipeMutationController(this._ref);

  RecipeRepository get _repository => _ref.read(recipeRepositoryProvider);

  Future<void> addRecipe(Recipe recipe) async {
    await _repository.addRecipe(recipe);
  }

  Future<void> updateRecipe(Recipe recipe) async {
    await _repository.updateRecipe(recipe);
  }

  Future<void> deleteRecipe(String id) async {
    await _repository.deleteRecipe(id);
  }

  Future<bool> toggleFavorite(String id) async {
    return await _repository.toggleFavorite(id);
  }

  /// Restores a deleted recipe (for Undo snackbar functionality).
  Future<void> restoreRecipe(Recipe recipe) async {
    await _repository.addRecipe(recipe);
  }

  /// Inserts sample Filipino recipes into Cloud Firestore.
  Future<void> seedSampleRecipes(List<Recipe> samples) async {
    for (final recipe in samples) {
      await _repository.addRecipe(recipe);
    }
  }
}

final recipeMutationControllerProvider =
    Provider<RecipeMutationController>((ref) {
  return RecipeMutationController(ref);
});
