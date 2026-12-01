import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/error_state_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../controllers/recipe_controller.dart';
import '../widgets/recipe_card.dart';

/// Screen presenting the user's bookmarked favorite recipes.
class FavoritesScreen extends ConsumerStatefulWidget {
  const FavoritesScreen({super.key});

  @override
  ConsumerState<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends ConsumerState<FavoritesScreen> {
  String _searchQuery = '';

  Future<void> _toggleFavorite(BuildContext context, String recipeId) async {
    try {
      await ref.read(recipeMutationControllerProvider).toggleFavorite(recipeId);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update favorite: $e'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final favoritesAsync = ref.watch(favoriteRecipesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorite Recipes'),
      ),
      body: favoritesAsync.when(
        loading: () => const LoadingView(message: 'Loading favorites...'),
        error: (err, _) => ErrorStateView(
          message: err.toString(),
          onRetry: () => ref.invalidate(favoriteRecipesProvider),
        ),
        data: (allFavorites) {
          if (allFavorites.isEmpty) {
            return EmptyStateView(
              icon: Icons.favorite_border_rounded,
              title: 'No Favorites Saved',
              message:
                  'Tap the heart icon on any recipe to add it here for quick access anytime.',
              actionLabel: 'Explore Recipes',
              onAction: () => context.go('/'),
            );
          }

          final filteredFavorites = _searchQuery.isEmpty
              ? allFavorites
              : allFavorites.where((r) {
                  final q = _searchQuery.toLowerCase();
                  return r.title.toLowerCase().contains(q) ||
                      r.category.toLowerCase().contains(q);
                }).toList();

          return Column(
            children: [
              // Search in favorites
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search saved favorites...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded, size: 20),
                            onPressed: () => setState(() => _searchQuery = ''),
                          )
                        : null,
                  ),
                  onChanged: (val) => setState(() => _searchQuery = val),
                ),
              ),

              Expanded(
                child: filteredFavorites.isEmpty
                    ? EmptyStateView(
                        icon: Icons.search_off_rounded,
                        title: 'No matches found',
                        message: 'No favorites match "$_searchQuery".',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                        itemCount: filteredFavorites.length,
                        separatorBuilder: (_, index) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final recipe = filteredFavorites[index];

                          return Dismissible(
                            key: Key('fav_dismiss_${recipe.id}'),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              decoration: BoxDecoration(
                                color: Colors.orange.shade700,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.heart_broken_rounded,
                                      color: Colors.white),
                                  SizedBox(height: 4),
                                  Text(
                                    'Unfavorite',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            onDismissed: (_) async {
                              final messenger = ScaffoldMessenger.of(context);
                              try {
                                await ref
                                    .read(recipeMutationControllerProvider)
                                    .toggleFavorite(recipe.id);
                                if (!context.mounted) return;
                                messenger.showSnackBar(
                                  SnackBar(
                                    content: Text(
                                        'Removed "${recipe.title}" from favorites'),
                                    action: SnackBarAction(
                                      label: 'Undo',
                                      onPressed: () =>
                                          _toggleFavorite(context, recipe.id),
                                    ),
                                  ),
                                );
                              } catch (e) {
                                if (!context.mounted) return;
                                messenger.showSnackBar(
                                  SnackBar(
                                    content: Text('Failed to update favorite: $e'),
                                    backgroundColor: Colors.red.shade700,
                                  ),
                                );
                              }
                            },
                            child: RecipeCard(
                              recipe: recipe,
                              onTap: () => context.push('/recipe/${recipe.id}'),
                              onFavoriteToggle: () =>
                                  _toggleFavorite(context, recipe.id),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
