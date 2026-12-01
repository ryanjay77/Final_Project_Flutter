import '../models/shopping_item.dart';

/// Contract for shopping list operations.
abstract class ShoppingRepository {
  Future<List<ShoppingItem>> getItems();
  Future<void> addItem(ShoppingItem item);
  Future<void> addItems(List<ShoppingItem> items);
  Future<bool> toggleItemBought(String id);
  Future<void> deleteItem(String id);
  Future<void> clearBoughtItems();
  Future<void> clearAll();
}

