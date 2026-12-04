import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';
import '../../domain/models/ingredient.dart';
import '../../domain/models/recipe.dart';

/// Free public REST API service (TheMealDB) for discovering already-made Filipino dishes.
class MealDbApiService {
  static const String _baseUrl = 'https://www.themealdb.com/api/json/v1/1';
  static const _uuid = Uuid();

  /// Fetches already-made Filipino dishes from TheMealDB API concurrently.
  Future<List<Recipe>> fetchFilipinoRecipes() async {
    final filterUri = Uri.parse('$_baseUrl/filter.php?a=Filipino');
    final response = await http.get(filterUri).timeout(const Duration(seconds: 12));

    if (response.statusCode != 200) {
      throw Exception('TheMealDB API returned status ${response.statusCode}');
    }

    final data = json.decode(response.body) as Map<String, dynamic>;
    final meals = data['meals'] as List<dynamic>?;
    if (meals == null || meals.isEmpty) return [];

    // Fetch full details concurrently so all Filipino dishes load quickly
    final futures = meals.take(18).map((item) async {
      final idMeal = item['idMeal']?.toString();
      if (idMeal == null) return null;

      try {
        final detailUri = Uri.parse('$_baseUrl/lookup.php?i=$idMeal');
        final detailRes =
            await http.get(detailUri).timeout(const Duration(seconds: 8));

        if (detailRes.statusCode == 200) {
          final detailData = json.decode(detailRes.body) as Map<String, dynamic>;
          final detailMeals = detailData['meals'] as List<dynamic>?;
          if (detailMeals != null && detailMeals.isNotEmpty) {
            final meal = detailMeals.first as Map<String, dynamic>;
            return _parseMealToRecipe(meal);
          }
        }
      } catch (_) {
        // Continue loading remaining meals if a single detail request fails
      }
      return null;
    });

    final results = await Future.wait(futures);
    return results.whereType<Recipe>().toList();
  }

  /// Converts TheMealDB JSON format into our clean Recipe domain entity.
  Recipe _parseMealToRecipe(Map<String, dynamic> meal) {
    final title = meal['strMeal'] as String? ?? 'Filipino Dish';
    final instructionsRaw = meal['strInstructions'] as String? ?? '';
    final imageUrl = meal['strMealThumb'] as String? ?? '';
    final category = _mapCategory(meal['strCategory'] as String?);

    // Extract dynamic ingredients and measurements
    final ingredients = <Ingredient>[];
    for (int i = 1; i <= 20; i++) {
      final name = (meal['strIngredient$i'] as String?)?.trim();
      final measure = (meal['strMeasure$i'] as String?)?.trim() ?? '';
      if (name != null && name.isNotEmpty) {
        ingredients.add(Ingredient(name: name, quantity: measure));
      }
    }

    // Split instructions into numbered steps
    final steps = instructionsRaw
        .split(RegExp(r'\r?\n|\.\s+'))
        .map((s) => s.trim().replaceAll(RegExp(r'^\d+[\.\)]\s*'), ''))
        .where((s) => s.isNotEmpty && s.length > 5)
        .toList();

    if (steps.isEmpty) {
      steps.add(instructionsRaw.isNotEmpty ? instructionsRaw : 'Cook to taste and enjoy!');
    }

    final now = DateTime.now();

    return Recipe(
      id: _uuid.v4(),
      title: title,
      description: 'Already-made Filipino dish sourced live from TheMealDB API.',
      category: category,
      difficulty: RecipeDifficulty.medium,
      prepTimeMinutes: 15,
      cookTimeMinutes: 25,
      servings: 4,
      imagePath: imageUrl,
      ingredients: ingredients,
      steps: steps,
      isFavorite: false,
      authorName: 'TheMealDB 🇵🇭',
      source: 'mealdb',
      createdAt: now,
      updatedAt: now,
    );
  }

  String _mapCategory(String? raw) {
    if (raw == null) return RecipeCategory.dinner;
    final lower = raw.toLowerCase();
    if (lower.contains('dessert')) return RecipeCategory.dessert;
    if (lower.contains('breakfast')) return RecipeCategory.breakfast;
    if (lower.contains('snack') || lower.contains('side')) return RecipeCategory.snacks;
    return RecipeCategory.dinner;
  }
}
