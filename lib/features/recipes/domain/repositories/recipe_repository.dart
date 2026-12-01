import '../models/recipe.dart';
import '../models/recipe_filter.dart';

/// Contract for recipe data operations backed by Cloud Firestore.
abstract class RecipeRepository {
  /// Streams real-time recipes matching optional filter/search criteria.
  Stream<List<Recipe>> watchRecipes({RecipeFilter? filter});

  /// Streams a single recipe by its unique ID in real time.
  Stream<Recipe?> watchRecipeById(String id);

  /// Retrieves recipes matching optional filter/search criteria.
  Future<List<Recipe>> getRecipes({RecipeFilter? filter});

  /// Fetches a single recipe by its unique ID.
  Future<Recipe?> getRecipeById(String id);

  /// Inserts a new recipe.
  Future<void> addRecipe(Recipe recipe);

  /// Updates an existing recipe.
  Future<void> updateRecipe(Recipe recipe);

  /// Deletes a recipe by its ID.
  Future<void> deleteRecipe(String id);

  /// Toggles favorite status for a recipe and returns the updated state.
  Future<bool> toggleFavorite(String id);

  /// Seeds sample recipes into Cloud Firestore only if the collection is empty.
  Future<void> seedInitialRecipesIfEmpty(List<Recipe> samples);
}
