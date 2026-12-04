import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/error_state_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../domain/models/recipe.dart';
import '../controllers/recipe_controller.dart';
import '../controllers/recipe_filter_controller.dart';
import '../widgets/category_filter_chips.dart';
import '../widgets/recipe_card.dart';
import '../widgets/recipe_search_bar.dart';

/// Home screen presenting the searchable, filterable recipe feed.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _isGridView = false;

  void _showFilterModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (modalContext) {
        return Consumer(
          builder: (context, ref, _) {
            final filter = ref.watch(recipeFilterProvider);
            final filterNotifier = ref.read(recipeFilterProvider.notifier);

            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Filter Recipes',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      TextButton(
                        onPressed: () {
                          filterNotifier.resetFilters();
                          Navigator.pop(modalContext);
                        },
                        child: const Text('Reset All'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Difficulty',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('All'),
                        selected: filter.difficulty == null,
                        onSelected: (_) => filterNotifier.setDifficulty(null),
                      ),
                      ...RecipeDifficulty.all.map((diff) {
                        return ChoiceChip(
                          label: Text(diff),
                          selected: filter.difficulty == diff,
                          onSelected: (selected) {
                            filterNotifier.setDifficulty(selected ? diff : null);
                          },
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Category',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('All'),
                        selected: filter.category == null,
                        onSelected: (_) => filterNotifier.setCategory(null),
                      ),
                      ...RecipeCategory.all.map((cat) {
                        return ChoiceChip(
                          label: Text(cat),
                          selected: filter.category == cat,
                          onSelected: (selected) {
                            filterNotifier.setCategory(selected ? cat : null);
                          },
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(modalContext),
                    child: const Text('Apply Filters'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _handleDelete(BuildContext context, Recipe recipe) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(recipeMutationControllerProvider).deleteRecipe(recipe.id);

      if (!context.mounted) return;
      messenger.clearSnackBars();
      messenger.showSnackBar(
        SnackBar(
          content: Text('Deleted "${recipe.title}" from Cloud Firestore'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () async {
              try {
                await ref
                    .read(recipeMutationControllerProvider)
                    .restoreRecipe(recipe);
              } catch (e) {
                messenger.showSnackBar(
                  SnackBar(
                    content: Text('Failed to restore recipe: $e'),
                    backgroundColor: Colors.red.shade700,
                  ),
                );
              }
            },
          ),
          duration: const Duration(seconds: 4),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text('Failed to delete "${recipe.title}": $e'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  Future<void> _handleToggleFavorite(BuildContext context, String recipeId) async {
    try {
      await ref.read(recipeMutationControllerProvider).toggleFavorite(recipeId);
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not update favorite: $e'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  void _openPostDish(BuildContext context) {
    final user = ref.read(currentUserProvider);
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please sign in or register to post your dish.'),
          action: SnackBarAction(
            label: 'Sign In',
            onPressed: () => context.push('/login'),
          ),
        ),
      );
      context.push('/login');
      return;
    }
    context.push('/recipe/add');
  }

  bool _canModifyRecipe(Recipe recipe) {
    final user = ref.read(currentUserProvider);
    if (user == null) return false;
    if (recipe.authorId == null || recipe.authorId!.isEmpty) return true;
    return recipe.authorId == user.uid;
  }

  @override
  Widget build(BuildContext context) {
    final recipesAsync = ref.watch(recipeListProvider);
    final filter = ref.watch(recipeFilterProvider);
    final filterNotifier = ref.read(recipeFilterProvider.notifier);
    final currentUser = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Book'),
        actions: [
          IconButton(
            icon: const Icon(Icons.travel_explore_rounded),
            tooltip: 'Filipino Online Recipes (MealDB API)',
            onPressed: () => context.push('/explore-api'),
          ),
          IconButton(
            icon: Icon(
              _isGridView ? Icons.view_list_rounded : Icons.grid_view_rounded,
            ),
            tooltip: _isGridView ? 'List view' : 'Grid view',
            onPressed: () {
              setState(() {
                _isGridView = !_isGridView;
              });
            },
          ),
          if (currentUser != null)
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: IconButton(
                tooltip: 'Signed in as ${currentUser.effectiveName}',
                onPressed: () => context.go('/settings'),
                icon: CircleAvatar(
                  radius: 14,
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                  child: Text(
                    currentUser.effectiveName[0].toUpperCase(),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
              ),
            )
          else
            TextButton.icon(
              onPressed: () => context.push('/login'),
              icon: const Icon(Icons.login_rounded, size: 18),
              label: const Text('Sign In'),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openPostDish(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Post Dish'),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(recipeListProvider);
          try {
            await ref.read(recipeListProvider.future);
          } catch (_) {
            // Error state is rendered by recipeListProvider.when(error: ...)
          }
        },
        child: Column(
          children: [
            // Search Bar & Filter Button
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: RecipeSearchBar(
                initialQuery: filter.searchQuery,
                hasActiveFilters: filter.hasActiveFilters,
                onQueryChanged: (query) => filterNotifier.setSearchQuery(query),
                onFilterTap: () => _showFilterModal(context),
              ),
            ),

            // Horizontal Category Filter Chips
            CategoryFilterChips(
              selectedCategory: filter.category,
              onCategorySelected: (cat) => filterNotifier.setCategory(cat),
            ),
            const SizedBox(height: 8),

            // Recipe Feed
            Expanded(
              child: recipesAsync.when(
                loading: () => const LoadingView(message: 'Loading delicious recipes...'),
                error: (err, stack) => ErrorStateView(
                  message: err.toString(),
                  onRetry: () => ref.invalidate(recipeListProvider),
                ),
                data: (recipes) {
                  if (recipes.isEmpty) {
                    if (filter.hasActiveFilters) {
                      return EmptyStateView(
                        icon: Icons.search_off_rounded,
                        title: 'No matching recipes',
                        message: 'Try adjusting your search terms or filter selection.',
                        actionLabel: 'Reset Filters',
                        onAction: () => filterNotifier.resetFilters(),
                      );
                    }
                    return EmptyStateView(
                      icon: Icons.menu_book_rounded,
                      title: 'Your Recipe Book is Empty',
                      message: 'Add your first culinary creation and start cooking!',
                      actionLabel: 'Post First Dish',
                      onAction: () => _openPostDish(context),
                    );
                  }

                  if (_isGridView) {
                    return GridView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.66,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: recipes.length,
                      itemBuilder: (context, index) {
                        final recipe = recipes[index];
                        return RecipeCard(
                          recipe: recipe,
                          onTap: () => context.push('/recipe/${recipe.id}'),
                          onFavoriteToggle: () =>
                              _handleToggleFavorite(context, recipe.id),
                        );
                      },
                    );
                  }

                  // List View with Swipe-to-Delete (Dismissible)
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                    itemCount: recipes.length,
                    separatorBuilder: (_, index) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final recipe = recipes[index];
                      return Dismissible(
                        key: Key('dismissible_${recipe.id}'),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          decoration: BoxDecoration(
                            color: Colors.red.shade600,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.delete_rounded, color: Colors.white),
                              SizedBox(height: 4),
                              Text(
                                'Delete',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        confirmDismiss: (direction) async {
                          if (!_canModifyRecipe(recipe)) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  ref.read(currentUserProvider) == null
                                      ? 'Please sign in to delete recipes.'
                                      : 'Only ${recipe.authorName ?? "the author"} can delete this posted dish.',
                                ),
                                action: ref.read(currentUserProvider) == null
                                    ? SnackBarAction(
                                        label: 'Sign In',
                                        onPressed: () => context.push('/login'),
                                      )
                                    : null,
                              ),
                            );
                            return false;
                          }

                          return await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Delete Recipe'),
                              content: Text(
                                  'Are you sure you want to delete "${recipe.title}"?'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text('Cancel'),
                                ),
                                FilledButton(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: Colors.red.shade600,
                                  ),
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: const Text('Delete'),
                                ),
                              ],
                            ),
                          );
                        },
                        onDismissed: (_) => _handleDelete(context, recipe),
                        child: RecipeCard(
                          recipe: recipe,
                          onTap: () => context.push('/recipe/${recipe.id}'),
                          onFavoriteToggle: () =>
                              _handleToggleFavorite(context, recipe.id),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
