import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/recipe_filter.dart';

/// Riverpod 3.0 Notifier managing search queries and filter selections.
class RecipeFilterNotifier extends Notifier<RecipeFilter> {
  @override
  RecipeFilter build() => const RecipeFilter();

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setCategory(String? category) {
    if (state.category == category) {
      // Toggle off if already selected
      state = state.copyWith(clearCategory: true);
    } else {
      state = state.copyWith(category: category);
    }
  }

  void setDifficulty(String? difficulty) {
    if (state.difficulty == difficulty) {
      // Toggle off if already selected
      state = state.copyWith(clearDifficulty: true);
    } else {
      state = state.copyWith(difficulty: difficulty);
    }
  }

  void setOnlyFavorites(bool onlyFavorites) {
    state = state.copyWith(onlyFavorites: onlyFavorites);
  }

  void resetFilters() {
    state = const RecipeFilter();
  }
}

final recipeFilterProvider =
    NotifierProvider<RecipeFilterNotifier, RecipeFilter>(() => RecipeFilterNotifier());
