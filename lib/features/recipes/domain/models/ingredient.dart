import 'dart:convert';

/// Represents an ingredient required for a recipe.
class Ingredient {
  final String name;
  final String quantity;
  final bool isCompleted;

  const Ingredient({
    required this.name,
    this.quantity = '',
    this.isCompleted = false,
  });

  Ingredient copyWith({
    String? name,
    String? quantity,
    bool? isCompleted,
  }) {
    return Ingredient(
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'quantity': quantity,
      'isCompleted': isCompleted ? 1 : 0,
    };
  }

  factory Ingredient.fromMap(Map<String, dynamic> map) {
    return Ingredient(
      name: map['name'] as String? ?? '',
      quantity: map['quantity'] as String? ?? '',
      isCompleted: (map['isCompleted'] == 1 || map['isCompleted'] == true),
    );
  }

  String toJson() => json.encode(toMap());

  factory Ingredient.fromJson(String source) =>
      Ingredient.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Ingredient &&
        other.name == name &&
        other.quantity == quantity &&
        other.isCompleted == isCompleted;
  }

  @override
  int get hashCode => name.hashCode ^ quantity.hashCode ^ isCompleted.hashCode;
}

