/// Encapsulates search and filter criteria for recipes.
class RecipeFilter {
  final String searchQuery;
  final String? category;
  final String? difficulty;
  final bool onlyFavorites;

  const RecipeFilter({
    this.searchQuery = '',
    this.category,
    this.difficulty,
    this.onlyFavorites = false,
  });

  bool get hasActiveFilters =>
      searchQuery.trim().isNotEmpty ||
      category != null ||
      difficulty != null ||
      onlyFavorites;

  RecipeFilter copyWith({
    String? searchQuery,
    String? category,
    String? difficulty,
    bool? onlyFavorites,
    bool clearCategory = false,
    bool clearDifficulty = false,
  }) {
    return RecipeFilter(
      searchQuery: searchQuery ?? this.searchQuery,
      category: clearCategory ? null : (category ?? this.category),
      difficulty: clearDifficulty ? null : (difficulty ?? this.difficulty),
      onlyFavorites: onlyFavorites ?? this.onlyFavorites,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RecipeFilter &&
        other.searchQuery == searchQuery &&
        other.category == category &&
        other.difficulty == difficulty &&
        other.onlyFavorites == onlyFavorites;
  }

  @override
  int get hashCode =>
      searchQuery.hashCode ^
      category.hashCode ^
      difficulty.hashCode ^
      onlyFavorites.hashCode;
}

