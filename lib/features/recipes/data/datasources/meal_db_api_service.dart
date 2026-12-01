import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';
import '../../domain/models/ingredient.dart';
import '../../domain/models/recipe.dart';

/// Free public REST API service (TheMealDB) for discovering online Filipino recipes.
class MealDbApiService {
  static const String _baseUrl = 'https://www.themealdb.com/api/json/v1/1';
  static const _uuid = Uuid();

  /// Fetches online Filipino recipes from TheMealDB API.
  Future<List<Recipe>> fetchFilipinoRecipes() async {
    try {
      final filterUri = Uri.parse('$_baseUrl/filter.php?a=Filipino');
      final response = await http.get(filterUri).timeout(const Duration(seconds: 8));

      if (response.statusCode != 200) {
        throw Exception('API returned status ${response.statusCode}');
      }

      final data = json.decode(response.body) as Map<String, dynamic>;
      final meals = data['meals'] as List<dynamic>?;
      if (meals == null || meals.isEmpty) return [];

      final recipes = <Recipe>[];

      // Fetch full details for each Filipino meal
      for (final item in meals.take(8)) {
        final idMeal = item['idMeal']?.toString();
        if (idMeal == null) continue;

        try {
          final detailUri = Uri.parse('$_baseUrl/lookup.php?i=$idMeal');
          final detailRes =
              await http.get(detailUri).timeout(const Duration(seconds: 5));

          if (detailRes.statusCode == 200) {
            final detailData = json.decode(detailRes.body) as Map<String, dynamic>;
            final detailMeals = detailData['meals'] as List<dynamic>?;
            if (detailMeals != null && detailMeals.isNotEmpty) {
              final meal = detailMeals.first as Map<String, dynamic>;
              recipes.add(_parseMealToRecipe(meal));
            }
          }
        } catch (_) {
          // If a single recipe detail fails, continue with others
          continue;
        }
      }

      return recipes;
    } catch (e) {
      // Return empty list on network failure
      return [];
    }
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
      description: 'Authentic Filipino $title sourced live from TheMealDB API.',
      category: category,
      difficulty: RecipeDifficulty.medium,
      prepTimeMinutes: 15,
      cookTimeMinutes: 25,
      servings: 4,
      imagePath: imageUrl,
      ingredients: ingredients,
      steps: steps,
      isFavorite: false,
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

