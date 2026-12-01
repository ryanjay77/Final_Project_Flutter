import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'database_seeder.dart';

/// Database singleton managing SQLite lifecycle, migrations, and seeding with fail-safe fallback.
class AppDatabase {
  static const String _databaseName = 'recipe_book.db';
  static const int _databaseVersion = 1;

  static const String tableRecipes = 'recipes';
  static const String tableShoppingItems = 'shopping_items';

  Database? _db;

  /// Returns the database instance, or null if SQLite is unavailable/timed out (e.g. on web).
  Future<Database?> get database async {
    if (_db != null && _db!.isOpen) {
      return _db;
    }
    try {
      _db = await _initDatabase().timeout(const Duration(seconds: 2));
      return _db;
    } catch (e) {
      // Fallback: If SQLite fails to open within 2s, return null so in-memory store activates instantly.
      return null;
    }
  }

  Future<Database?> _initDatabase() async {
    if (kIsWeb) {
      // Return null on Web to immediately use the ultra-fast web memory store
      return null;
    }

    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = p.join(documentsDirectory.path, _databaseName);

    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onOpen: _onOpen,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableRecipes (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        category TEXT NOT NULL,
        difficulty TEXT NOT NULL,
        prepTimeMinutes INTEGER NOT NULL,
        cookTimeMinutes INTEGER NOT NULL,
        servings INTEGER NOT NULL,
        imagePath TEXT NOT NULL,
        ingredientsJson TEXT NOT NULL,
        stepsJson TEXT NOT NULL,
        isFavorite INTEGER NOT NULL DEFAULT 0,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');

    await db.execute('CREATE INDEX idx_recipes_category ON $tableRecipes(category);');
    await db.execute('CREATE INDEX idx_recipes_isFavorite ON $tableRecipes(isFavorite);');

    await _createShoppingTable(db);
    await _seedInitialData(db);
  }

  Future<void> _onOpen(Database db) async {
    await _createShoppingTable(db);

    final count = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM $tableRecipes'),
    );
    if (count == 0) {
      await _seedInitialData(db);
    }
  }

  Future<void> _createShoppingTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $tableShoppingItems (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        quantity TEXT NOT NULL,
        recipeTitle TEXT,
        isBought INTEGER NOT NULL DEFAULT 0,
        createdAt TEXT NOT NULL
      )
    ''');
  }

  Future<void> _seedInitialData(Database db) async {
    final initialRecipes = DatabaseSeeder.getInitialRecipes();
    final batch = db.batch();
    for (final recipe in initialRecipes) {
      batch.insert(
        tableRecipes,
        recipe.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<void> close() async {
    if (_db != null && _db!.isOpen) {
      await _db!.close();
      _db = null;
    }
  }
}
