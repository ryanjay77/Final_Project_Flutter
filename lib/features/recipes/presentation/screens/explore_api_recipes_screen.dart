import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/utils/image_helper.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/error_state_view.dart';
import '../../../../core/widgets/loading_view.dart';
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

/// Screen displaying live Filipino recipes fetched directly from TheMealDB API.
class ExploreApiRecipesScreen extends ConsumerWidget {
  const ExploreApiRecipesScreen({super.key});

  Future<void> _importRecipe(BuildContext context, WidgetRef ref, Recipe recipe) async {
    try {
      await ref.read(recipeMutationControllerProvider).addRecipe(recipe);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Imported "${recipe.title}" into Cloud Firestore Recipe Book!'),
            action: SnackBarAction(
              label: 'View',
              onPressed: () => context.push('/recipe/${recipe.id}'),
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final onlineRecipesAsync = ref.watch(onlineFilipinoRecipesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Text('🇵🇭 Filipino Recipes (API)'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh API',
            onPressed: () => ref.invalidate(onlineFilipinoRecipesProvider),
          ),
        ],
      ),
      body: onlineRecipesAsync.when(
        loading: () => const LoadingView(
          message: 'Fetching authentic Filipino dishes from TheMealDB API...',
        ),
        error: (err, _) => ErrorStateView(
          title: 'Connection Issue',
          message: 'Unable to reach the recipe API. Check your internet connection.',
          onRetry: () => ref.invalidate(onlineFilipinoRecipesProvider),
        ),
        data: (recipes) {
          if (recipes.isEmpty) {
            return EmptyStateView(
              icon: Icons.cloud_off_rounded,
              title: 'No API Recipes Found',
              message:
                  'Could not retrieve live Filipino dishes at this moment. You can still create custom recipes offline!',
              actionLabel: 'Retry API',
              onAction: () => ref.invalidate(onlineFilipinoRecipesProvider),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: recipes.length,
            separatorBuilder: (_, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final recipe = recipes[index];

              return Card(
                clipBehavior: Clip.antiAlias,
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
                              color: Colors.black.withValues(alpha: 0.65),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('🇵🇭 ', style: TextStyle(fontSize: 12)),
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
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  recipe.title,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                              DifficultyBadge(difficulty: recipe.difficulty),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            recipe.description,
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Icon(Icons.kitchen_rounded,
                                  size: 16, color: Colors.grey.shade600),
                              const SizedBox(width: 4),
                              Text(
                                '${recipe.ingredients.length} ingredients',
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Icon(Icons.format_list_numbered_rounded,
                                  size: 16, color: Colors.grey.shade600),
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
                                onPressed: () =>
                                    _importRecipe(context, ref, recipe),
                                icon: const Icon(Icons.download_rounded, size: 18),
                                label: const Text('Import to App'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

