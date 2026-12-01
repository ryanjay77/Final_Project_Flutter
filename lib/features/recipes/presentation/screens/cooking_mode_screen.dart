import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/error_state_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../domain/models/recipe.dart';
import '../controllers/recipe_controller.dart';

/// Fullscreen step-by-step cooking companion with embedded kitchen timer.
class CookingModeScreen extends ConsumerStatefulWidget {
  final String recipeId;

  const CookingModeScreen({super.key, required this.recipeId});

  @override
  ConsumerState<CookingModeScreen> createState() => _CookingModeScreenState();
}

class _CookingModeScreenState extends ConsumerState<CookingModeScreen> {
  int _currentStepIndex = 0;

  // Embedded Kitchen Timer State
  Timer? _countdownTimer;
  int _timerTotalSeconds = 0;
  int _timerRemainingSeconds = 0;
  bool _isTimerRunning = false;

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _startTimer(int minutes) {
    _countdownTimer?.cancel();
    setState(() {
      _timerTotalSeconds = minutes * 60;
      _timerRemainingSeconds = _timerTotalSeconds;
      _isTimerRunning = true;
    });

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timerRemainingSeconds > 0) {
        setState(() {
          _timerRemainingSeconds--;
        });
      } else {
        timer.cancel();
        setState(() {
          _isTimerRunning = false;
        });
        if (mounted) {
          _showTimerCompletedDialog();
        }
      }
    });
  }

  void _toggleTimerPause() {
    if (_isTimerRunning) {
      _countdownTimer?.cancel();
      setState(() => _isTimerRunning = false);
    } else if (_timerRemainingSeconds > 0) {
      setState(() => _isTimerRunning = true);
      _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_timerRemainingSeconds > 0) {
          setState(() => _timerRemainingSeconds--);
        } else {
          timer.cancel();
          setState(() => _isTimerRunning = false);
          if (mounted) {
            _showTimerCompletedDialog();
          }
        }
      });
    }
  }

  void _resetTimer() {
    _countdownTimer?.cancel();
    setState(() {
      _timerRemainingSeconds = 0;
      _timerTotalSeconds = 0;
      _isTimerRunning = false;
    });
  }

  void _showTimerCompletedDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.alarm_on_rounded, color: Colors.orange, size: 28),
            SizedBox(width: 8),
            Text('Timer Finished!'),
          ],
        ),
        content: const Text(
          'Your kitchen timer has finished. Check on your cooking!',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  /// Extracts suggested minutes from step text (e.g. "bake for 15 minutes" -> 15)
  int? _extractTimerMinutes(String stepText) {
    final regex = RegExp(r'(\d+)(?:-(\d+))?\s*(?:minute|min)s?', caseSensitive: false);
    final match = regex.firstMatch(stepText);
    if (match != null) {
      final highValue = match.group(2);
      final valueStr = highValue ?? match.group(1)!;
      return int.tryParse(valueStr);
    }
    return null;
  }

  void _showIngredientsSheet(Recipe recipe) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          maxChildSize: 0.9,
          minChildSize: 0.4,
          expand: false,
          builder: (_, scrollController) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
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
                  Text(
                    'Ingredients Reference',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.separated(
                      controller: scrollController,
                      itemCount: recipe.ingredients.length,
                      separatorBuilder: (_, index) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final ing = recipe.ingredients[index];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(ing.name, style: const TextStyle(fontWeight: FontWeight.w500)),
                          trailing: ing.quantity.isNotEmpty
                              ? Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.4),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    ing.quantity,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(context).colorScheme.primary,
                                    ),
                                  ),
                                )
                              : null,
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showCompletionCelebration(Recipe recipe) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Color(0xFFE8F5E9),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                color: Color(0xFF2E7D32),
                size: 64,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Bon Appétit! 🎉',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'You have completed all instructions for "${recipe.title}". Enjoy your meal!',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade700, height: 1.4),
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.pop(); // Return to details screen
            },
            child: const Text('Finish Cooking'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final recipeAsync = ref.watch(recipeDetailProvider(widget.recipeId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kitchen Cooking Mode'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
          tooltip: 'Exit cooking mode',
        ),
      ),
      body: recipeAsync.when(
        loading: () => const LoadingView(message: 'Preparing cooking assistant...'),
        error: (err, _) => ErrorStateView(message: err.toString()),
        data: (recipe) {
          if (recipe == null) {
            return const ErrorStateView(
              title: 'Recipe not found',
              message: 'Could not load recipe steps.',
            );
          }

          final totalSteps = recipe.steps.length;
          final currentStepText = recipe.steps[_currentStepIndex];
          final detectedTimerMinutes = _extractTimerMinutes(currentStepText);

          return SafeArea(
            child: Column(
              children: [
                // Top Progress Indicator
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Step ${_currentStepIndex + 1} of $totalSteps',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          Text(
                            recipe.title,
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: (_currentStepIndex + 1) / totalSteps,
                          minHeight: 6,
                          backgroundColor: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
                          valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
                        ),
                      ),
                    ],
                  ),
                ),

                const Divider(height: 1),

                // Main Content Area
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Large Step Instruction Badge & Text
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundColor: theme.colorScheme.primary,
                              child: Text(
                                '${_currentStepIndex + 1}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                currentStepText,
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  height: 1.45,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),

                        // Interactive Kitchen Countdown Timer
                        if (_timerTotalSeconds > 0)
                          _buildActiveTimerCard(theme)
                        else if (detectedTimerMinutes != null)
                          _buildSuggestedTimerCard(theme, detectedTimerMinutes),

                        const SizedBox(height: 24),

                        // Quick Reference to Ingredients
                        OutlinedButton.icon(
                          onPressed: () => _showIngredientsSheet(recipe),
                          icon: const Icon(Icons.list_alt_rounded),
                          label: Text('Check Ingredients (${recipe.ingredients.length})'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Bottom Action Bar
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.scaffoldBackgroundColor,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Previous Step Button
                      if (_currentStepIndex > 0)
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              setState(() {
                                _currentStepIndex--;
                                _resetTimer();
                              });
                            },
                            icon: const Icon(Icons.arrow_back_rounded),
                            label: const Text('Previous'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(50),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        )
                      else
                        const Spacer(),

                      const SizedBox(width: 12),

                      // Next / Complete Button
                      Expanded(
                        flex: 2,
                        child: FilledButton.icon(
                          onPressed: () {
                            if (_currentStepIndex < totalSteps - 1) {
                              setState(() {
                                _currentStepIndex++;
                                _resetTimer();
                              });
                            } else {
                              _showCompletionCelebration(recipe);
                            }
                          },
                          icon: Icon(
                            _currentStepIndex < totalSteps - 1
                                ? Icons.arrow_forward_rounded
                                : Icons.done_all_rounded,
                          ),
                          label: Text(
                            _currentStepIndex < totalSteps - 1
                                ? 'Next Step'
                                : 'Complete Cooking',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(50),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSuggestedTimerCard(ThemeData theme, int minutes) {
    return Card(
      color: theme.colorScheme.primaryContainer.withValues(alpha: 0.25),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.timer_outlined, color: theme.colorScheme.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Kitchen Timer', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(
                    'Step suggests ${Formatters.formatDuration(minutes)}',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                ],
              ),
            ),
            FilledButton.tonal(
              onPressed: () => _startTimer(minutes),
              child: Text('Start $minutes min'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveTimerCard(ThemeData theme) {
    final minutes = _timerRemainingSeconds ~/ 60;
    final seconds = _timerRemainingSeconds % 60;
    final timeStr =
        '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    final progress = _timerTotalSeconds > 0
        ? (_timerRemainingSeconds / _timerTotalSeconds)
        : 0.0;

    return Card(
      color: theme.colorScheme.primaryContainer.withValues(alpha: 0.35),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.timer_rounded, color: theme.colorScheme.primary),
                    const SizedBox(width: 8),
                    const Text('Active Cooking Timer', style: TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: 20),
                  onPressed: _resetTimer,
                  tooltip: 'Dismiss timer',
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              timeStr,
              style: TextStyle(
                fontSize: 44,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: Colors.grey.shade300,
                valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FilledButton.icon(
                  onPressed: _toggleTimerPause,
                  icon: Icon(_isTimerRunning ? Icons.pause_rounded : Icons.play_arrow_rounded),
                  label: Text(_isTimerRunning ? 'Pause' : 'Resume'),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: _resetTimer,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Reset'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

