import '../../features/recipes/domain/models/recipe.dart';
import '../errors/app_exceptions.dart';

/// Shared input validators for Recipe forms and Cloud Firestore persistence.
class RecipeValidators {
  RecipeValidators._();

  static const int minTitleLength = 3;
  static const int maxTitleLength = 100;
  static const int maxDescriptionLength = 500;
  static const int maxMinutes = 1440;
  static const int minServings = 1;
  static const int maxServings = 100;
  static const int minIngredientNameLength = 2;
  static const int maxIngredientNameLength = 80;
  static const int maxIngredientQuantityLength = 40;
  static const int minStepLength = 5;
  static const int maxStepLength = 500;

  static String? validateTitle(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter a recipe title';
    }
    if (trimmed.length < minTitleLength) {
      return 'Title must be at least $minTitleLength characters';
    }
    if (trimmed.length > maxTitleLength) {
      return 'Title cannot exceed $maxTitleLength characters';
    }
    return null;
  }

  static String? validateDescription(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.length > maxDescriptionLength) {
      return 'Description cannot exceed $maxDescriptionLength characters';
    }
    return null;
  }

  static String? validateMinutes(String? value, {String label = 'Time'}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Required';
    }
    final parsed = int.tryParse(trimmed);
    if (parsed == null) {
      return 'Enter whole number';
    }
    if (parsed < 0 || parsed > maxMinutes) {
      return '$label must be 0–$maxMinutes mins';
    }
    return null;
  }

  static String? validateServings(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Required';
    }
    final parsed = int.tryParse(trimmed);
    if (parsed == null) {
      return 'Enter whole number';
    }
    if (parsed < minServings || parsed > maxServings) {
      return '$minServings–$maxServings only';
    }
    return null;
  }

  static String? validateIngredientName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Ingredient name is required';
    }
    if (trimmed.length < minIngredientNameLength) {
      return 'At least $minIngredientNameLength chars';
    }
    if (trimmed.length > maxIngredientNameLength) {
      return 'Max $maxIngredientNameLength chars';
    }
    return null;
  }

  static String? validateIngredientQuantity(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.length > maxIngredientQuantityLength) {
      return 'Max $maxIngredientQuantityLength chars';
    }
    return null;
  }

  static String? validateStep(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Step instruction cannot be empty';
    }
    if (trimmed.length < minStepLength) {
      return 'Step must be at least $minStepLength characters';
    }
    if (trimmed.length > maxStepLength) {
      return 'Step cannot exceed $maxStepLength characters';
    }
    return null;
  }

  static String? validateImageUrl(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter an image URL';
    }
    final uri = Uri.tryParse(trimmed);
    if (uri == null ||
        !(uri.isScheme('http') || uri.isScheme('https')) ||
        uri.host.isEmpty) {
      return 'Enter a valid http:// or https:// image URL';
    }
    return null;
  }

  /// Validates an entire [Recipe] domain entity before writing to Cloud Firestore.
  /// Throws [RecipeValidationException] on the first validation failure.
  static void validateRecipe(Recipe recipe) {
    if (recipe.id.trim().isEmpty) {
      throw const RecipeValidationException('Recipe ID cannot be empty.');
    }

    final titleError = validateTitle(recipe.title);
    if (titleError != null) {
      throw RecipeValidationException(titleError);
    }

    final descError = validateDescription(recipe.description);
    if (descError != null) {
      throw RecipeValidationException(descError);
    }

    if (!RecipeCategory.all.contains(recipe.category)) {
      throw RecipeValidationException(
        'Invalid category "${recipe.category}".',
      );
    }

    if (!RecipeDifficulty.all.contains(recipe.difficulty)) {
      throw RecipeValidationException(
        'Invalid difficulty "${recipe.difficulty}".',
      );
    }

    if (recipe.prepTimeMinutes < 0 || recipe.prepTimeMinutes > maxMinutes) {
      throw const RecipeValidationException(
        'Preparation time must be between 0 and $maxMinutes minutes.',
      );
    }

    if (recipe.cookTimeMinutes < 0 || recipe.cookTimeMinutes > maxMinutes) {
      throw const RecipeValidationException(
        'Cooking time must be between 0 and $maxMinutes minutes.',
      );
    }

    if (recipe.servings < minServings || recipe.servings > maxServings) {
      throw const RecipeValidationException(
        'Servings must be between $minServings and $maxServings.',
      );
    }

    if (recipe.ingredients.isEmpty) {
      throw const RecipeValidationException(
        'Please include at least one ingredient.',
      );
    }

    for (final ing in recipe.ingredients) {
      final nameError = validateIngredientName(ing.name);
      if (nameError != null) {
        throw RecipeValidationException('Ingredient error: $nameError');
      }
      final qtyError = validateIngredientQuantity(ing.quantity);
      if (qtyError != null) {
        throw RecipeValidationException('Ingredient quantity error: $qtyError');
      }
    }

    if (recipe.steps.isEmpty) {
      throw const RecipeValidationException(
        'Please include at least one cooking instruction step.',
      );
    }

    for (var i = 0; i < recipe.steps.length; i++) {
      final stepError = validateStep(recipe.steps[i]);
      if (stepError != null) {
        throw RecipeValidationException('Step ${i + 1}: $stepError');
      }
    }
  }
}
