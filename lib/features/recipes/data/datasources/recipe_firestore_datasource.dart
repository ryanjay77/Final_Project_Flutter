import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/errors/app_exceptions.dart';
import '../../../../core/utils/recipe_validators.dart';
import '../../domain/models/recipe.dart';
import '../../domain/models/recipe_filter.dart';

/// Cloud Firestore data source providing complete CRUD operations for recipes.
class RecipeFirestoreDatasource {
  static const String collectionName = 'recipes';

  final FirebaseFirestore firestore;

  RecipeFirestoreDatasource({required this.firestore});

  CollectionReference<Map<String, dynamic>> get _recipesRef =>
      firestore.collection(collectionName);

  /// CREATE: Validates and saves a new recipe document in Cloud Firestore.
  Future<void> createRecipe(Recipe recipe) async {
    RecipeValidators.validateRecipe(recipe);

    try {
      await _recipesRef.doc(recipe.id).set(recipe.toFirestore());
    } on FirebaseException catch (e) {
      throw FirestoreStorageException.fromFirebaseException(e);
    } catch (e) {
      throw FirestoreStorageException(
        'Failed to save recipe to Cloud Firestore: $e',
        cause: e,
      );
    }
  }

  /// READ (Real-time Stream): Listens to the `recipes` collection in real time
  /// and applies search/category/difficulty/favorite filters client-side so
  /// flexible multi-field filtering works without composite index failures.
  Stream<List<Recipe>> watchRecipes({RecipeFilter? filter}) {
    return _recipesRef
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          final all = snapshot.docs.map(Recipe.fromFirestore).toList();
          return _applyFilter(all, filter);
        })
        .handleError((Object error, StackTrace stackTrace) {
          if (error is FirebaseException) {
            throw FirestoreStorageException.fromFirebaseException(error);
          }
          throw FirestoreStorageException(
            'Unable to stream recipes from Cloud Firestore: $error',
            cause: error,
          );
        });
  }

  /// READ (Single Document Stream): Watches a single recipe document by ID.
  Stream<Recipe?> watchRecipeById(String id) {
    if (id.trim().isEmpty) {
      return Stream.error(
        const RecipeValidationException('Recipe ID cannot be empty.'),
      );
    }

    return _recipesRef.doc(id).snapshots().map((doc) {
      if (!doc.exists) return null;
      return Recipe.fromFirestore(doc);
    }).handleError((Object error, StackTrace stackTrace) {
      if (error is FirebaseException) {
        throw FirestoreStorageException.fromFirebaseException(error);
      }
      throw FirestoreStorageException(
        'Unable to load recipe details from Cloud Firestore: $error',
        cause: error,
      );
    });
  }

  /// READ (One-Time Fetch): Retrieves recipes matching [filter] from Firestore.
  Future<List<Recipe>> getRecipes({RecipeFilter? filter}) async {
    try {
      final snapshot =
          await _recipesRef.orderBy('createdAt', descending: true).get();
      final all = snapshot.docs.map(Recipe.fromFirestore).toList();
      return _applyFilter(all, filter);
    } on FirebaseException catch (e) {
      throw FirestoreStorageException.fromFirebaseException(e);
    } catch (e) {
      throw FirestoreStorageException(
        'Failed to fetch recipes from Cloud Firestore: $e',
        cause: e,
      );
    }
  }

  /// READ (One-Time By ID): Retrieves a single recipe document by its ID.
  Future<Recipe?> getRecipeById(String id) async {
    if (id.trim().isEmpty) {
      throw const RecipeValidationException('Recipe ID cannot be empty.');
    }

    try {
      final doc = await _recipesRef.doc(id).get();
      if (!doc.exists) return null;
      return Recipe.fromFirestore(doc);
    } on FirebaseException catch (e) {
      throw FirestoreStorageException.fromFirebaseException(e);
    } catch (e) {
      throw FirestoreStorageException(
        'Failed to load recipe from Cloud Firestore: $e',
        cause: e,
      );
    }
  }

  /// UPDATE: Validates and modifies an existing recipe document in Firestore.
  Future<void> updateRecipe(Recipe recipe) async {
    RecipeValidators.validateRecipe(recipe);

    try {
      final updated = recipe.copyWith(updatedAt: DateTime.now());
      await _recipesRef.doc(updated.id).update(updated.toFirestore());
    } on FirebaseException catch (e) {
      throw FirestoreStorageException.fromFirebaseException(e);
    } catch (e) {
      throw FirestoreStorageException(
        'Failed to update recipe in Cloud Firestore: $e',
        cause: e,
      );
    }
  }

  /// UPDATE (Atomic Favorite Toggle): Flips `isFavorite` via a transaction.
  Future<bool> toggleFavorite(String id) async {
    if (id.trim().isEmpty) {
      throw const RecipeValidationException('Recipe ID cannot be empty.');
    }

    try {
      return await firestore.runTransaction<bool>((transaction) async {
        final docRef = _recipesRef.doc(id);
        final snapshot = await transaction.get(docRef);
        if (!snapshot.exists) {
          throw const FirestoreStorageException(
            'Cannot favorite a recipe that no longer exists.',
            code: 'not-found',
          );
        }

        final current = Recipe.fromFirestore(snapshot);
        final newStatus = !current.isFavorite;
        transaction.update(docRef, {
          'isFavorite': newStatus,
          'updatedAt': Timestamp.now(),
        });
        return newStatus;
      });
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw FirestoreStorageException.fromFirebaseException(e);
    } catch (e) {
      throw FirestoreStorageException(
        'Failed to update favorite status: $e',
        cause: e,
      );
    }
  }

  /// DELETE: Removes a recipe document from Cloud Firestore by its ID.
  Future<void> deleteRecipe(String id) async {
    if (id.trim().isEmpty) {
      throw const RecipeValidationException('Recipe ID cannot be empty.');
    }

    try {
      await _recipesRef.doc(id).delete();
    } on FirebaseException catch (e) {
      throw FirestoreStorageException.fromFirebaseException(e);
    } catch (e) {
      throw FirestoreStorageException(
        'Failed to delete recipe from Cloud Firestore: $e',
        cause: e,
      );
    }
  }

  /// Seeds sample Filipino recipes into Cloud Firestore when the collection is empty.
  Future<void> seedInitialRecipesIfEmpty(List<Recipe> samples) async {
    if (samples.isEmpty) return;

    try {
      final existing = await _recipesRef.limit(1).get();
      if (existing.docs.isNotEmpty) return;

      final batch = firestore.batch();
      for (final recipe in samples) {
        RecipeValidators.validateRecipe(recipe);
        batch.set(_recipesRef.doc(recipe.id), recipe.toFirestore());
      }
      await batch.commit();
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw FirestoreStorageException.fromFirebaseException(e);
    } catch (e) {
      throw FirestoreStorageException(
        'Failed to seed recipes into Cloud Firestore: $e',
        cause: e,
      );
    }
  }

  List<Recipe> _applyFilter(List<Recipe> recipes, RecipeFilter? filter) {
    if (filter == null) return recipes;

    var filtered = recipes;

    if (filter.onlyFavorites) {
      filtered = filtered.where((r) => r.isFavorite).toList();
    }
    if (filter.category != null && filter.category!.isNotEmpty) {
      filtered = filtered.where((r) => r.category == filter.category).toList();
    }
    if (filter.difficulty != null && filter.difficulty!.isNotEmpty) {
      filtered =
          filtered.where((r) => r.difficulty == filter.difficulty).toList();
    }

    final query = filter.searchQuery.trim().toLowerCase();
    if (query.isNotEmpty) {
      filtered = filtered.where((r) {
        final matchesTitle = r.title.toLowerCase().contains(query);
        final matchesIngredient =
            r.ingredients.any((ing) => ing.name.toLowerCase().contains(query));
        return matchesTitle || matchesIngredient;
      }).toList();
    }

    return filtered;
  }
}
