import '../../domain/models/recipe.dart';
import '../../domain/models/recipe_filter.dart';
import '../../domain/repositories/recipe_repository.dart';
import '../datasources/recipe_firestore_datasource.dart';

/// Concrete implementation of [RecipeRepository] backed by Cloud Firestore.
class RecipeRepositoryImpl implements RecipeRepository {
  final RecipeFirestoreDatasource firestoreDatasource;

  RecipeRepositoryImpl({required this.firestoreDatasource});

  @override
  Stream<List<Recipe>> watchRecipes({RecipeFilter? filter}) {
    return firestoreDatasource.watchRecipes(filter: filter);
  }

  @override
  Stream<Recipe?> watchRecipeById(String id) {
    return firestoreDatasource.watchRecipeById(id);
  }

  @override
  Future<List<Recipe>> getRecipes({RecipeFilter? filter}) {
    return firestoreDatasource.getRecipes(filter: filter);
  }

  @override
  Future<Recipe?> getRecipeById(String id) {
    return firestoreDatasource.getRecipeById(id);
  }

  @override
  Future<void> addRecipe(Recipe recipe) {
    return firestoreDatasource.createRecipe(recipe);
  }

  @override
  Future<void> updateRecipe(Recipe recipe) {
    return firestoreDatasource.updateRecipe(recipe);
  }

  @override
  Future<void> deleteRecipe(String id) {
    return firestoreDatasource.deleteRecipe(id);
  }

  @override
  Future<bool> toggleFavorite(String id) {
    return firestoreDatasource.toggleFavorite(id);
  }

  @override
  Future<void> seedInitialRecipesIfEmpty(List<Recipe> samples) {
    return firestoreDatasource.seedInitialRecipesIfEmpty(samples);
  }
}
