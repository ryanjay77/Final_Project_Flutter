/// Represents an item on the shopping list.
class ShoppingItem {
  final String id;
  final String name;
  final String quantity;
  final String? recipeTitle;
  final bool isBought;
  final DateTime createdAt;

  const ShoppingItem({
    required this.id,
    required this.name,
    this.quantity = '',
    this.recipeTitle,
    this.isBought = false,
    required this.createdAt,
  });

  ShoppingItem copyWith({
    String? id,
    String? name,
    String? quantity,
    String? recipeTitle,
    bool? isBought,
    DateTime? createdAt,
  }) {
    return ShoppingItem(
      id: id ?? this.id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      recipeTitle: recipeTitle ?? this.recipeTitle,
      isBought: isBought ?? this.isBought,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'quantity': quantity,
      'recipeTitle': recipeTitle,
      'isBought': isBought ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ShoppingItem.fromMap(Map<String, dynamic> map) {
    return ShoppingItem(
      id: map['id'] as String,
      name: map['name'] as String? ?? '',
      quantity: map['quantity'] as String? ?? '',
      recipeTitle: map['recipeTitle'] as String?,
      isBought: (map['isBought'] == 1 || map['isBought'] == true),
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

