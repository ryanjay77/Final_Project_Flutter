import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'ingredient.dart';

/// Supported recipe categories
class RecipeCategory {
  static const String breakfast = 'Breakfast';
  static const String lunch = 'Lunch';
  static const String dinner = 'Dinner';
  static const String dessert = 'Dessert';
  static const String snacks = 'Snacks';
  static const String drinks = 'Drinks';

  static const List<String> all = [
    breakfast,
    lunch,
    dinner,
    dessert,
    snacks,
    drinks,
  ];
}

/// Supported difficulty levels
class RecipeDifficulty {
  static const String easy = 'Easy';
  static const String medium = 'Medium';
  static const String hard = 'Hard';

  static const List<String> all = [easy, medium, hard];
}

/// Core domain entity for a Recipe in the app.
class Recipe {
  final String id;
  final String title;
  final String description;
  final String category;
  final String difficulty;
  final int prepTimeMinutes;
  final int cookTimeMinutes;
  final int servings;
  final String imagePath;
  final List<Ingredient> ingredients;
  final List<String> steps;
  final bool isFavorite;
  final String? authorId;
  final String? authorName;
  final String source;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.difficulty,
    required this.prepTimeMinutes,
    required this.cookTimeMinutes,
    required this.servings,
    required this.imagePath,
    required this.ingredients,
    required this.steps,
    this.isFavorite = false,
    this.authorId,
    this.authorName,
    this.source = 'community',
    required this.createdAt,
    required this.updatedAt,
  });

  int get totalTimeMinutes => prepTimeMinutes + cookTimeMinutes;

  Recipe copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    String? difficulty,
    int? prepTimeMinutes,
    int? cookTimeMinutes,
    int? servings,
    String? imagePath,
    List<Ingredient>? ingredients,
    List<String>? steps,
    bool? isFavorite,
    String? authorId,
    String? authorName,
    String? source,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Recipe(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
      prepTimeMinutes: prepTimeMinutes ?? this.prepTimeMinutes,
      cookTimeMinutes: cookTimeMinutes ?? this.cookTimeMinutes,
      servings: servings ?? this.servings,
      imagePath: imagePath ?? this.imagePath,
      ingredients: ingredients ?? this.ingredients,
      steps: steps ?? this.steps,
      isFavorite: isFavorite ?? this.isFavorite,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      source: source ?? this.source,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Converts the Recipe into a Cloud Firestore document Map using native types.
  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'difficulty': difficulty,
      'prepTimeMinutes': prepTimeMinutes,
      'cookTimeMinutes': cookTimeMinutes,
      'servings': servings,
      'imagePath': imagePath,
      'ingredients': ingredients.map((e) => e.toMap()).toList(),
      'steps': steps,
      'isFavorite': isFavorite,
      if (authorId != null && authorId!.isNotEmpty) 'authorId': authorId,
      if (authorName != null && authorName!.isNotEmpty)
        'authorName': authorName,
      'source': source,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  /// Reconstructs a Recipe entity from a Cloud Firestore [DocumentSnapshot].
  factory Recipe.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};

    List<Ingredient> parsedIngredients = [];
    final rawIngredients = data['ingredients'];
    if (rawIngredients is List) {
      parsedIngredients = rawIngredients
          .whereType<Map>()
          .map((item) => Ingredient.fromMap(Map<String, dynamic>.from(item)))
          .toList();
    } else if (data['ingredientsJson'] is String) {
      final decoded = json.decode(data['ingredientsJson'] as String);
      if (decoded is List) {
        parsedIngredients = decoded
            .whereType<Map>()
            .map((item) => Ingredient.fromMap(Map<String, dynamic>.from(item)))
            .toList();
      }
    }

    List<String> parsedSteps = [];
    final rawSteps = data['steps'];
    if (rawSteps is List) {
      parsedSteps = rawSteps.map((e) => e.toString()).toList();
    } else if (data['stepsJson'] is String) {
      final decoded = json.decode(data['stepsJson'] as String);
      if (decoded is List) {
        parsedSteps = decoded.map((e) => e.toString()).toList();
      }
    }

    DateTime parseDate(dynamic raw) {
      if (raw is Timestamp) return raw.toDate();
      if (raw is String) return DateTime.tryParse(raw) ?? DateTime.now();
      return DateTime.now();
    }

    return Recipe(
      id: doc.id,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      category: data['category'] as String? ?? RecipeCategory.dinner,
      difficulty: data['difficulty'] as String? ?? RecipeDifficulty.medium,
      prepTimeMinutes: (data['prepTimeMinutes'] as num?)?.toInt() ?? 0,
      cookTimeMinutes: (data['cookTimeMinutes'] as num?)?.toInt() ?? 0,
      servings: (data['servings'] as num?)?.toInt() ?? 1,
      imagePath: data['imagePath'] as String? ?? '',
      ingredients: parsedIngredients,
      steps: parsedSteps,
      isFavorite: data['isFavorite'] == true || data['isFavorite'] == 1,
      authorId: data['authorId'] as String?,
      authorName: data['authorName'] as String?,
      source: data['source'] as String? ?? 'community',
      createdAt: parseDate(data['createdAt']),
      updatedAt: parseDate(data['updatedAt']),
    );
  }

  /// Converts the Recipe into a database-compatible Map for SQLite.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'difficulty': difficulty,
      'prepTimeMinutes': prepTimeMinutes,
      'cookTimeMinutes': cookTimeMinutes,
      'servings': servings,
      'imagePath': imagePath,
      'ingredientsJson': json.encode(ingredients.map((e) => e.toMap()).toList()),
      'stepsJson': json.encode(steps),
      'isFavorite': isFavorite ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  /// Reconstructs a Recipe entity from a database record Map.
  factory Recipe.fromMap(Map<String, dynamic> map) {
    List<Ingredient> parsedIngredients = [];
    if (map['ingredientsJson'] != null) {
      final decoded = json.decode(map['ingredientsJson'] as String);
      if (decoded is List) {
        parsedIngredients = decoded
            .map((item) => Ingredient.fromMap(item as Map<String, dynamic>))
            .toList();
      }
    }

    List<String> parsedSteps = [];
    if (map['stepsJson'] != null) {
      final decoded = json.decode(map['stepsJson'] as String);
      if (decoded is List) {
        parsedSteps = decoded.map((e) => e.toString()).toList();
      }
    }

    return Recipe(
      id: map['id'] as String,
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      category: map['category'] as String? ?? RecipeCategory.dinner,
      difficulty: map['difficulty'] as String? ?? RecipeDifficulty.medium,
      prepTimeMinutes: (map['prepTimeMinutes'] as num?)?.toInt() ?? 0,
      cookTimeMinutes: (map['cookTimeMinutes'] as num?)?.toInt() ?? 0,
      servings: (map['servings'] as num?)?.toInt() ?? 1,
      imagePath: map['imagePath'] as String? ?? '',
      ingredients: parsedIngredients,
      steps: parsedSteps,
      isFavorite: (map['isFavorite'] == 1 || map['isFavorite'] == true),
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'] as String) ?? DateTime.now()
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? DateTime.tryParse(map['updatedAt'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  String toJson() => json.encode(toMap());

  factory Recipe.fromJson(String source) =>
      Recipe.fromMap(json.decode(source) as Map<String, dynamic>);
}

