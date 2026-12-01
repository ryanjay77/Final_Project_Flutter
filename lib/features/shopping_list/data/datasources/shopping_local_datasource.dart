import 'package:sqflite/sqflite.dart';
import '../../../../core/database/app_database.dart';
import '../../domain/models/shopping_item.dart';

/// Local data source for shopping list items with SQLite and in-memory fallback.
class ShoppingLocalDatasource {
  final AppDatabase appDatabase;

  // In-memory cache ensures instantaneous responsiveness and web platform support
  static final List<ShoppingItem> _memoryItems = [];

  ShoppingLocalDatasource({required this.appDatabase});

  Future<List<ShoppingItem>> getItems() async {
    final db = await appDatabase.database;
    if (db != null) {
      try {
        final maps = await db.query(
          AppDatabase.tableShoppingItems,
          orderBy: 'isBought ASC, createdAt DESC',
        );
        return maps.map((map) => ShoppingItem.fromMap(map)).toList();
      } catch (_) {
        // Fall back to memory
      }
    }
    final sorted = List<ShoppingItem>.from(_memoryItems);
    sorted.sort((a, b) {
      if (a.isBought != b.isBought) {
        return a.isBought ? 1 : -1;
      }
      return b.createdAt.compareTo(a.createdAt);
    });
    return sorted;
  }

  Future<void> insertItem(ShoppingItem item) async {
    final db = await appDatabase.database;
    if (db != null) {
      try {
        await db.insert(
          AppDatabase.tableShoppingItems,
          item.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      } catch (_) {}
    }
    _memoryItems.removeWhere((i) => i.id == item.id);
    _memoryItems.add(item);
  }

  Future<void> insertItems(List<ShoppingItem> items) async {
    final db = await appDatabase.database;
    if (db != null) {
      try {
        final batch = db.batch();
        for (final item in items) {
          batch.insert(
            AppDatabase.tableShoppingItems,
            item.toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
        await batch.commit(noResult: true);
      } catch (_) {}
    }
    for (final item in items) {
      _memoryItems.removeWhere((i) => i.id == item.id);
      _memoryItems.add(item);
    }
  }

  Future<bool> toggleItemBought(String id) async {
    final db = await appDatabase.database;
    if (db != null) {
      try {
        final results = await db.query(
          AppDatabase.tableShoppingItems,
          where: 'id = ?',
          whereArgs: [id],
          limit: 1,
        );
        if (results.isNotEmpty) {
          final current = ShoppingItem.fromMap(results.first);
          final newStatus = !current.isBought;
          await db.update(
            AppDatabase.tableShoppingItems,
            {'isBought': newStatus ? 1 : 0},
            where: 'id = ?',
            whereArgs: [id],
          );
          final index = _memoryItems.indexWhere((i) => i.id == id);
          if (index != -1) {
            _memoryItems[index] = _memoryItems[index].copyWith(isBought: newStatus);
          }
          return newStatus;
        }
      } catch (_) {}
    }
    final index = _memoryItems.indexWhere((i) => i.id == id);
    if (index != -1) {
      final newStatus = !_memoryItems[index].isBought;
      _memoryItems[index] = _memoryItems[index].copyWith(isBought: newStatus);
      return newStatus;
    }
    return false;
  }

  Future<void> deleteItem(String id) async {
    final db = await appDatabase.database;
    if (db != null) {
      try {
        await db.delete(
          AppDatabase.tableShoppingItems,
          where: 'id = ?',
          whereArgs: [id],
        );
      } catch (_) {}
    }
    _memoryItems.removeWhere((i) => i.id == id);
  }

  Future<void> clearBoughtItems() async {
    final db = await appDatabase.database;
    if (db != null) {
      try {
        await db.delete(
          AppDatabase.tableShoppingItems,
          where: 'isBought = 1',
        );
      } catch (_) {}
    }
    _memoryItems.removeWhere((i) => i.isBought);
  }

  Future<void> clearAll() async {
    final db = await appDatabase.database;
    if (db != null) {
      try {
        await db.delete(AppDatabase.tableShoppingItems);
      } catch (_) {}
    }
    _memoryItems.clear();
  }
}
