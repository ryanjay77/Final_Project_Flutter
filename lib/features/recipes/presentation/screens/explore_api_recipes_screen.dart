import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/utils/image_helper.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/error_state_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/datasources/meal_db_api_service.dart';
import '../../domain/models/recipe.dart';
import '../controllers/recipe_controller.dart';
import '../widgets/difficulty_badge.dart';

final mealDbApiServiceProvider = Provider<MealDbApiService>((ref) {
  return MealDbApiService();
});

final onlineFilipinoRecipesProvider =
    FutureProvider.autoDispose<List<Recipe>>((ref) async {
  final api = ref.watch(mealDbApiServiceProvider);
  return api.fetchFilipinoRecipes();
});

/// Screen displaying already-made Filipino dishes fetched live from TheMealDB API.
class ExploreApiRecipesScreen extends ConsumerStatefulWidget {
  const ExploreApiRecipesScreen({super.key});

  @override
  ConsumerState<ExploreApiRecipesScreen> createState() =>
      _ExploreApiRecipesScreenState();
}

class _ExploreApiRecipesScreenState
    extends ConsumerState<ExploreApiRecipesScreen> {
  String _searchQuery = '';

  Future<void> _importRecipe(
    BuildContext context,
    Recipe recipe,
  ) async {
    final currentUser = ref.read(currentUserProvider);
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Sign in or register to save/post dishes to your Cloud Firestore book.',
          ),
          action: SnackBarAction(
            label: 'Sign In',
            onPressed: () => context.push('/login'),
          ),
        ),
      );
      context.push('/login');
      return;
    }

    final toSave = recipe.copyWith(
      authorId: currentUser.uid,
      authorName: '${currentUser.effectiveName} (MealDB)',
      source: 'mealdb',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    try {
      await ref.read(recipeMutationControllerProvider).addRecipe(toSave);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Saved "${recipe.title}" into Cloud Firestore Recipe Book!'),
            action: SnackBarAction(
              label: 'View',
              onPressed: () => context.push('/recipe/${toSave.id}'),
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to import "${recipe.title}": $e'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  void _showRecipePreview(BuildContext context, Recipe recipe) {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (modalCtx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.85,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (_, scrollController) {
            return Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.all(20),
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: RecipeImageView(
                          imagePath: recipe.imagePath,
                          height: 200,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              recipe.title,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          DifficultyBadge(difficulty: recipe.difficulty),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${recipe.category} • Already-made Filipino dish via TheMealDB API',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Ingredients (${recipe.ingredients.length})',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Card(
                        margin: EdgeInsets.zero,
                        child: Column(
                          children: recipe.ingredients.map((ing) {
                            return ListTile(
                              dense: true,
                              leading: const Icon(Icons.check_circle_outline,
                                  size: 18),
                              title: Text(ing.name),
                              trailing: ing.quantity.isNotEmpty
                                  ? Text(
                                      ing.quantity,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: theme.colorScheme.primary,
                                      ),
                                    )
                                  : null,
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Instructions (${recipe.steps.length})',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...recipe.steps.asMap().entries.map((entry) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 13,
                                backgroundColor: theme.colorScheme.primary,
                                child: Text(
                                  '${entry.key + 1}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  entry.value,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    height: 1.45,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.pop(modalCtx);
                      _importRecipe(context, recipe);
                    },
                    icon: const Icon(Icons.bookmark_add_rounded),
                    label: const Text('Save to My Recipe Book'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onlineRecipesAsync = ref.watch(onlineFilipinoRecipesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('🇵🇭 Filipino Dishes (MealDB)'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh MealDB API',
            onPressed: () => ref.invalidate(onlineFilipinoRecipesProvider),
          ),
        ],
      ),
      body: onlineRecipesAsync.when(
        loading: () => const LoadingView(
          message: 'Fetching already-made Filipino dishes from TheMealDB API...',
        ),
        error: (err, _) => ErrorStateView(
          title: 'Connection Issue',
          message:
              'Unable to reach TheMealDB API ($err). Check your internet connection.',
          onRetry: () => ref.invalidate(onlineFilipinoRecipesProvider),
        ),
        data: (recipes) {
          if (recipes.isEmpty) {
            return EmptyStateView(
              icon: Icons.cloud_off_rounded,
              title: 'No API Recipes Found',
              message:
                  'Could not retrieve live Filipino dishes at this moment. Try refreshing!',
              actionLabel: 'Retry API',
              onAction: () => ref.invalidate(onlineFilipinoRecipesProvider),
            );
          }

          final filtered = _searchQuery.trim().isEmpty
              ? recipes
              : recipes.where((r) {
                  final q = _searchQuery.trim().toLowerCase();
                  return r.title.toLowerCase().contains(q) ||
                      r.ingredients
                          .any((i) => i.name.toLowerCase().contains(q));
                }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search MealDB Filipino dishes or ingredients...',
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
                child: filtered.isEmpty
                    ? EmptyStateView(
                        icon: Icons.search_off_rounded,
                        title: 'No matching Filipino dishes',
                        message:
                            'No MealDB dishes matched "$_searchQuery".',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        itemCount: filtered.length,
                        separatorBuilder: (_, index) =>
                            const SizedBox(height: 16),
                        itemBuilder: (context, index) {
                          final recipe = filtered[index];

                          return Card(
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () => _showRecipePreview(context, recipe),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Stack(
                                    children: [
                                      RecipeImageView(
                                        imagePath: recipe.imagePath,
                                        height: 180,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                      ),
                                      Positioned(
                                        top: 10,
                                        left: 10,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: Colors.black
                                                .withValues(alpha: 0.65),
                                            borderRadius:
                                                BorderRadius.circular(20),
                                          ),
                                          child: const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text('🇵🇭 ',
                                                  style:
                                                      TextStyle(fontSize: 12)),
                                              Text(
                                                'TheMealDB API',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                recipe.title,
                                                style: theme
                                                    .textTheme.titleMedium
                                                    ?.copyWith(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 18,
                                                ),
                                              ),
                                            ),
                                            DifficultyBadge(
                                                difficulty: recipe.difficulty),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          'Tap card to read full ingredients & steps',
                                          style: TextStyle(
                                            color: Colors.grey.shade600,
                                            fontSize: 13,
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        Row(
                                          children: [
                                            Icon(Icons.kitchen_rounded,
                                                size: 16,
                                                color: Colors.grey.shade600),
                                            const SizedBox(width: 4),
                                            Text(
                                              '${recipe.ingredients.length} ingredients',
                                              style: TextStyle(
                                                color: Colors.grey.shade600,
                                                fontSize: 12,
                                              ),
                                            ),
                                            const SizedBox(width: 16),
                                            Icon(
                                                Icons
                                                    .format_list_numbered_rounded,
                                                size: 16,
                                                color: Colors.grey.shade600),
                                            const SizedBox(width: 4),
                                            Text(
                                              '${recipe.steps.length} steps',
                                              style: TextStyle(
                                                color: Colors.grey.shade600,
                                                fontSize: 12,
                                              ),
                                            ),
                                            const Spacer(),
                                            FilledButton.icon(
                                              onPressed: () => _importRecipe(
                                                  context, recipe),
                                              icon: const Icon(
                                                  Icons.download_rounded,
                                                  size: 18),
                                              label: const Text('Save to Book'),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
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
