import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/image_helper.dart';
import '../../../../core/utils/quantity_scaler.dart';
import '../../../../core/widgets/error_state_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../domain/models/recipe.dart';
import '../controllers/recipe_controller.dart';
import '../widgets/difficulty_badge.dart';

/// Screen presenting the full recipe information, ingredients checklist, servings scaler, and step-by-step guide.
class RecipeDetailsScreen extends ConsumerStatefulWidget {
  final String recipeId;

  const RecipeDetailsScreen({super.key, required this.recipeId});

  @override
  ConsumerState<RecipeDetailsScreen> createState() =>
      _RecipeDetailsScreenState();
}

class _RecipeDetailsScreenState extends ConsumerState<RecipeDetailsScreen> {
  final Set<int> _checkedIngredients = {};
  int? _customServings;

  Future<void> _confirmDelete(BuildContext context, Recipe recipe) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Recipe'),
        content: Text('Are you sure you want to delete "${recipe.title}"?'),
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

    if (confirmed == true && context.mounted) {
      final messenger = ScaffoldMessenger.of(context);
      try {
        await ref
            .read(recipeMutationControllerProvider)
            .deleteRecipe(recipe.id);

        if (context.mounted) {
          context.pop();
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
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          messenger.showSnackBar(
            SnackBar(
              content: Text('Failed to delete "${recipe.title}": $e'),
              backgroundColor: Colors.red.shade700,
            ),
          );
        }
      }
    }
  }

  void _shareRecipe(BuildContext context, Recipe recipe) {
    final buffer = StringBuffer();
    buffer.writeln('🍳 ${recipe.title}');
    buffer.writeln('Category: ${recipe.category} | Difficulty: ${recipe.difficulty}');
    buffer.writeln('Prep: ${recipe.prepTimeMinutes}m | Cook: ${recipe.cookTimeMinutes}m | Servings: ${recipe.servings}');
    buffer.writeln();
    if (recipe.description.isNotEmpty) {
      buffer.writeln(recipe.description);
      buffer.writeln();
    }
    buffer.writeln('🛒 Ingredients:');
    for (final ing in recipe.ingredients) {
      buffer.writeln('• ${ing.quantity.isNotEmpty ? '${ing.quantity} ' : ''}${ing.name}');
    }
    buffer.writeln();
    buffer.writeln('📝 Instructions:');
    for (int i = 0; i < recipe.steps.length; i++) {
      buffer.writeln('${i + 1}. ${recipe.steps[i]}');
    }

    Clipboard.setData(ClipboardData(text: buffer.toString()));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Recipe copied to clipboard! Ready to paste and share.'),
        duration: Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final recipeAsync = ref.watch(recipeDetailProvider(widget.recipeId));

    return Scaffold(
      floatingActionButton: recipeAsync.hasValue && recipeAsync.value != null
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/recipe/${recipeAsync.value!.id}/cook'),
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Cook Mode'),
            )
          : null,
      body: recipeAsync.when(
        loading: () => const LoadingView(message: 'Loading recipe details...'),
        error: (err, _) => Scaffold(
          appBar: AppBar(),
          body: ErrorStateView(
            message: err.toString(),
            onRetry: () => ref.invalidate(recipeDetailProvider(widget.recipeId)),
          ),
        ),
        data: (recipe) {
          if (recipe == null) {
            return Scaffold(
              appBar: AppBar(),
              body: const ErrorStateView(
                title: 'Recipe Not Found',
                message: 'This recipe may have been removed or does not exist.',
              ),
            );
          }

          final currentServings = _customServings ?? recipe.servings;
          final scaleMultiplier = currentServings / recipe.servings;
          final currentUser = ref.watch(currentUserProvider);
          final canModify = currentUser != null &&
              (recipe.authorId == null ||
                  recipe.authorId!.isEmpty ||
                  recipe.authorId == currentUser.uid);

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                stretch: true,
                backgroundColor: theme.scaffoldBackgroundColor,
                leading: CircleAvatar(
                  backgroundColor: Colors.black.withValues(alpha: 0.4),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                    onPressed: () => context.pop(),
                  ),
                ),
                actions: [
                  CircleAvatar(
                    backgroundColor: Colors.black.withValues(alpha: 0.4),
                    child: IconButton(
                      icon: const Icon(Icons.share_rounded, color: Colors.white),
                      onPressed: () => _shareRecipe(context, recipe),
                      tooltip: 'Share recipe',
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: Colors.black.withValues(alpha: 0.4),
                    child: IconButton(
                      icon: Icon(
                        recipe.isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: recipe.isFavorite ? Colors.redAccent : Colors.white,
                      ),
                      onPressed: () async {
                        try {
                          await ref
                              .read(recipeMutationControllerProvider)
                              .toggleFavorite(recipe.id);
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
                      },
                      tooltip: 'Toggle favorite',
                    ),
                  ),
                  if (canModify) ...[
                    const SizedBox(width: 8),
                    CircleAvatar(
                      backgroundColor: Colors.black.withValues(alpha: 0.4),
                      child: IconButton(
                        icon: const Icon(Icons.edit_rounded, color: Colors.white),
                        onPressed: () => context.push('/recipe/edit/${recipe.id}'),
                        tooltip: 'Edit recipe',
                      ),
                    ),
                    const SizedBox(width: 8),
                    CircleAvatar(
                      backgroundColor: Colors.black.withValues(alpha: 0.4),
                      child: IconButton(
                        icon: const Icon(Icons.delete_outline_rounded, color: Colors.white),
                        onPressed: () => _confirmDelete(context, recipe),
                        tooltip: 'Delete recipe',
                      ),
                    ),
                  ],
                  const SizedBox(width: 12),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Hero(
                        tag: 'recipe-image-${recipe.id}',
                        child: RecipeImageView(
                          imagePath: recipe.imagePath,
                          fit: BoxFit.cover,
                        ),
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.55),
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.7),
                            ],
                            stops: const [0.0, 0.5, 1.0],
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 16,
                        left: 16,
                        right: 16,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                recipe.category,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              recipe.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                shadows: [
                                  Shadow(
                                    offset: Offset(0, 1),
                                    blurRadius: 3,
                                    color: Colors.black87,
                                  ),
                                ],
                              ),
                            ),
                            if (recipe.authorName != null &&
                                recipe.authorName!.trim().isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Posted by ${recipe.authorName}',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildStatRow(theme, recipe, currentServings),
                      const SizedBox(height: 20),

                      if (recipe.description.trim().isNotEmpty) ...[
                        Text(
                          'Description',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          recipe.description,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.5,
                            color: theme.textTheme.bodySmall?.color,
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],

                      // Servings Scaler & Ingredients Checklist Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Ingredients (${recipe.ingredients.length})',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          // Servings Adjuster (+ / -)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                InkWell(
                                  onTap: currentServings > 1
                                      ? () => setState(() => _customServings = currentServings - 1)
                                      : null,
                                  borderRadius: BorderRadius.circular(16),
                                  child: const Padding(
                                    padding: EdgeInsets.all(4.0),
                                    child: Icon(Icons.remove_rounded, size: 16),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                  child: Text(
                                    '$currentServings servings',
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                ),
                                InkWell(
                                  onTap: () => setState(() => _customServings = currentServings + 1),
                                  borderRadius: BorderRadius.circular(16),
                                  child: const Padding(
                                    padding: EdgeInsets.all(4.0),
                                    child: Icon(Icons.add_rounded, size: 16),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tap items to check off as you cook. Quantities auto-scale with servings:',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade600,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      const SizedBox(height: 10),

                      Card(
                        margin: EdgeInsets.zero,
                        child: ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: recipe.ingredients.length,
                          separatorBuilder: (_, index) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final ing = recipe.ingredients[index];
                            final isChecked = _checkedIngredients.contains(index);
                            final scaledQty = QuantityScaler.scale(ing.quantity, scaleMultiplier);

                            return CheckboxListTile(
                              value: isChecked,
                              dense: true,
                              contentPadding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              title: Text(
                                ing.name,
                                style: TextStyle(
                                  decoration: isChecked
                                      ? TextDecoration.lineThrough
                                      : null,
                                  color: isChecked ? Colors.grey : null,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              secondary: scaledQty.isNotEmpty
                                  ? Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: isChecked
                                            ? Colors.grey.shade200
                                            : theme.colorScheme.primaryContainer
                                                .withValues(alpha: 0.4),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        scaledQty,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: isChecked
                                              ? Colors.grey
                                              : theme.colorScheme.primary,
                                        ),
                                      ),
                                    )
                                  : null,
                              onChanged: (val) {
                                setState(() {
                                  if (val == true) {
                                    _checkedIngredients.add(index);
                                  } else {
                                    _checkedIngredients.remove(index);
                                  }
                                });
                              },
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 28),

                      Text(
                        'Step-by-Step Instructions (${recipe.steps.length})',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: recipe.steps.length,
                        separatorBuilder: (_, index) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final step = recipe.steps[index];
                          final stepNum = index + 1;

                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 14,
                                backgroundColor: theme.colorScheme.primary,
                                child: Text(
                                  '$stepNum',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: theme.cardTheme.color,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: theme.dividerColor.withValues(alpha: 0.1),
                                    ),
                                  ),
                                  child: Text(
                                    step,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      height: 1.45,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 80), // Padding for floating action button
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatRow(ThemeData theme, Recipe recipe, int currentServings) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.08)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            icon: Icons.access_time_rounded,
            label: 'Prep',
            value: Formatters.formatDuration(recipe.prepTimeMinutes),
          ),
          Container(height: 30, width: 1, color: theme.dividerColor),
          _buildStatItem(
            icon: Icons.cookie_outlined,
            label: 'Cook',
            value: Formatters.formatDuration(recipe.cookTimeMinutes),
          ),
          Container(height: 30, width: 1, color: theme.dividerColor),
          _buildStatItem(
            icon: Icons.people_outline_rounded,
            label: 'Servings',
            value: '$currentServings',
          ),
          Container(height: 30, width: 1, color: theme.dividerColor),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Difficulty',
                style: TextStyle(fontSize: 11, color: Colors.grey),
              ),
              const SizedBox(height: 4),
              DifficultyBadge(difficulty: recipe.difficulty),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: Colors.grey),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
