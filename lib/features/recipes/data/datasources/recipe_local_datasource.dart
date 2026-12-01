import '../../../../core/database/app_database.dart';
import '../../../../core/database/database_seeder.dart';
import '../../domain/models/recipe.dart';
import '../../domain/models/recipe_filter.dart';

/// Local data source supporting SQLite persistence with an instant in-memory fallback.
class RecipeLocalDatasource {
  final AppDatabase appDatabase;

  // In-memory fallback cache that ensures 0ms load times and web support
  static final List<Recipe> _memoryRecipes = DatabaseSeeder.getInitialRecipes();

  RecipeLocalDatasource({required this.appDatabase});

  /// Retrieves recipes applying any search/filter criteria.
  Future<List<Recipe>> getRecipes({RecipeFilter? filter}) async {
    final db = await appDatabase.database;

    if (db != null) {
      try {
        final whereClauses = <String>[];
        final whereArgs = <dynamic>[];

        if (filter != null) {
          if (filter.onlyFavorites) {
            whereClauses.add('isFavorite = 1');
          }

          if (filter.category != null && filter.category!.isNotEmpty) {
            whereClauses.add('category = ?');
            whereArgs.add(filter.category);
          }

          if (filter.difficulty != null && filter.difficulty!.isNotEmpty) {
            whereClauses.add('difficulty = ?');
            whereArgs.add(filter.difficulty);
          }

          final query = filter.searchQuery.trim();
          if (query.isNotEmpty) {
            whereClauses.add('(title LIKE ? OR ingredientsJson LIKE ?)');
            whereArgs.add('%$query%');
            whereArgs.add('%$query%');
          }
        }

        final whereString =
            whereClauses.isNotEmpty ? whereClauses.join(' AND ') : null;

        final maps = await db.query(
          AppDatabase.tableRecipes,
          where: whereString,
          whereArgs: whereArgs.isNotEmpty ? whereArgs : null,
          orderBy: 'createdAt DESC',
        );

        if (maps.isNotEmpty) {
          return maps.map((map) => Recipe.fromMap(map)).toList();
        }
      } catch (_) {
        // Fallback to memory cache on any database query error
      }
    }

    // In-memory filter processing (for Web or instant fallback)
    var list = List<Recipe>.from(_memoryRecipes);

    if (filter != null) {
      if (filter.onlyFavorites) {
        list = list.where((r) => r.isFavorite).toList();
      }
      if (filter.category != null && filter.category!.isNotEmpty) {
        list = list.where((r) => r.category == filter.category).toList();
      }
      if (filter.difficulty != null && filter.difficulty!.isNotEmpty) {
        list = list.where((r) => r.difficulty == filter.difficulty).toList();
      }
      final query = filter.searchQuery.trim().toLowerCase();
      if (query.isNotEmpty) {
        list = list.where((r) {
          final matchesTitle = r.title.toLowerCase().contains(query);
          final matchesIngredient = r.ingredients
              .any((ing) => ing.name.toLowerCase().contains(query));
          return matchesTitle || matchesIngredient;
        }).toList();
      }
    }

    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  /// Retrieves a recipe by its ID.
  Future<Recipe?> getRecipeById(String id) async {
    final db = await appDatabase.database;
    if (db != null) {
      try {
        final results = await db.query(
          AppDatabase.tableRecipes,
          where: 'id = ?',
          whereArgs: [id],
          limit: 1,
        );
        if (results.isNotEmpty) {
          return Recipe.fromMap(results.first);
        }
      } catch (_) {}
    }

    final index = _memoryRecipes.indexWhere((r) => r.id == id);
    return index != -1 ? _memoryRecipes[index] : null;
  }

  /// Inserts a new recipe.
  Future<void> insertRecipe(Recipe recipe) async {
    _memoryRecipes.removeWhere((r) => r.id == recipe.id);
    _memoryRecipes.insert(0, recipe);

    final db = await appDatabase.database;
    if (db != null) {
      try {
        await db.insert(
          AppDatabase.tableRecipes,
          recipe.toMap(),
        );
      } catch (_) {}
    }
  }

  /// Updates an existing recipe.
  Future<void> updateRecipe(Recipe recipe) async {
    final index = _memoryRecipes.indexWhere((r) => r.id == recipe.id);
    if (index != -1) {
      _memoryRecipes[index] = recipe;
    } else {
      _memoryRecipes.add(recipe);
    }

    final db = await appDatabase.database;
    if (db != null) {
      try {
        await db.update(
          AppDatabase.tableRecipes,
          recipe.toMap(),
          where: 'id = ?',
          whereArgs: [recipe.id],
        );
      } catch (_) {}
    }
  }

  /// Deletes a recipe by its ID.
  Future<void> deleteRecipe(String id) async {
    _memoryRecipes.removeWhere((r) => r.id == id);

    final db = await appDatabase.database;
    if (db != null) {
      try {
        await db.delete(
          AppDatabase.tableRecipes,
          where: 'id = ?',
          whereArgs: [id],
        );
      } catch (_) {}
    }
  }

  /// Toggles favorite status for a recipe.
  Future<bool> toggleFavorite(String id) async {
    bool newStatus = false;

    final index = _memoryRecipes.indexWhere((r) => r.id == id);
    if (index != -1) {
      final current = _memoryRecipes[index];
      newStatus = !current.isFavorite;
      _memoryRecipes[index] = current.copyWith(
        isFavorite: newStatus,
        updatedAt: DateTime.now(),
      );
    }

    final db = await appDatabase.database;
    if (db != null) {
      try {
        final current = await getRecipeById(id);
        if (current != null) {
          newStatus = !current.isFavorite;
          await db.update(
            AppDatabase.tableRecipes,
            {
              'isFavorite': newStatus ? 1 : 0,
              'updatedAt': DateTime.now().toIso8601String(),
            },
            where: 'id = ?',
            whereArgs: [id],
          );
        }
      } catch (_) {}
    }

    return newStatus;
  }
}
