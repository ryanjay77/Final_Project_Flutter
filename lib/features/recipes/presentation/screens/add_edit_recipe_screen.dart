import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/errors/app_exceptions.dart';
import '../../../../core/utils/image_helper.dart';
import '../../../../core/utils/recipe_validators.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../domain/models/ingredient.dart';
import '../../domain/models/recipe.dart';
import '../controllers/recipe_controller.dart';
import '../widgets/ingredient_input_row.dart';

/// Form screen for adding a new recipe or editing an existing one.
class AddEditRecipeScreen extends ConsumerStatefulWidget {
  final String? recipeId;

  const AddEditRecipeScreen({super.key, this.recipeId});

  @override
  ConsumerState<AddEditRecipeScreen> createState() =>
      _AddEditRecipeScreenState();
}

class _IngredientControllers {
  final TextEditingController nameController;
  final TextEditingController quantityController;

  _IngredientControllers({String name = '', String quantity = ''})
      : nameController = TextEditingController(text: name),
        quantityController = TextEditingController(text: quantity);

  void dispose() {
    nameController.dispose();
    quantityController.dispose();
  }
}

class _AddEditRecipeScreenState extends ConsumerState<AddEditRecipeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _prepTimeController;
  late final TextEditingController _cookTimeController;
  late final TextEditingController _servingsController;

  String _category = RecipeCategory.dinner;
  String _difficulty = RecipeDifficulty.medium;
  String _imagePath = '';
  bool _isFavorite = false;
  String? _authorId;
  String? _authorName;
  String _source = 'community';
  DateTime? _createdAt;

  final List<_IngredientControllers> _ingredientRows = [];
  final List<TextEditingController> _stepControllers = [];

  bool _isInit = false;
  bool _isLoading = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _descriptionController = TextEditingController();
    _prepTimeController = TextEditingController(text: '15');
    _cookTimeController = TextEditingController(text: '20');
    _servingsController = TextEditingController(text: '4');
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInit) {
      if (widget.recipeId != null) {
        _loadExistingRecipe(widget.recipeId!);
      } else {
        // Defaults: 2 ingredient rows, 2 step rows
        _addIngredientRow();
        _addIngredientRow();
        _addStepRow();
        _addStepRow();
      }
      _isInit = true;
    }
  }

  Future<void> _loadExistingRecipe(String id) async {
    setState(() => _isLoading = true);
    try {
      final recipe = await ref.read(recipeRepositoryProvider).getRecipeById(id);
      if (recipe != null && mounted) {
        _titleController.text = recipe.title;
        _descriptionController.text = recipe.description;
        _prepTimeController.text = recipe.prepTimeMinutes.toString();
        _cookTimeController.text = recipe.cookTimeMinutes.toString();
        _servingsController.text = recipe.servings.toString();
        _category = recipe.category;
        _difficulty = recipe.difficulty;
        _imagePath = recipe.imagePath;
        _isFavorite = recipe.isFavorite;
        _authorId = recipe.authorId;
        _authorName = recipe.authorName;
        _source = recipe.source;
        _createdAt = recipe.createdAt;

        _ingredientRows.clear();
        for (final ing in recipe.ingredients) {
          _ingredientRows.add(
            _IngredientControllers(name: ing.name, quantity: ing.quantity),
          );
        }
        if (_ingredientRows.isEmpty) _addIngredientRow();

        _stepControllers.clear();
        for (final step in recipe.steps) {
          _stepControllers.add(TextEditingController(text: step));
        }
        if (_stepControllers.isEmpty) _addStepRow();
      } else if (recipe == null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Recipe not found in Cloud Firestore.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load recipe: $e'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _addIngredientRow({String name = '', String quantity = ''}) {
    setState(() {
      _ingredientRows.add(_IngredientControllers(name: name, quantity: quantity));
    });
  }

  void _removeIngredientRow(int index) {
    if (_ingredientRows.length > 1) {
      setState(() {
        final row = _ingredientRows.removeAt(index);
        row.dispose();
      });
    }
  }

  void _addStepRow([String text = '']) {
    setState(() {
      _stepControllers.add(TextEditingController(text: text));
    });
  }

  void _removeStepRow(int index) {
    if (_stepControllers.length > 1) {
      setState(() {
        final ctrl = _stepControllers.removeAt(index);
        ctrl.dispose();
      });
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    Navigator.pop(context); // Close bottom sheet
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );
      if (picked != null) {
        setState(() {
          _imagePath = picked.path;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to pick image: $e')),
        );
      }
    }
  }

  void _showImagePickerModal() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.camera_alt_rounded),
                  title: const Text('Take Photo from Camera'),
                  onTap: () => _pickImage(ImageSource.camera),
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library_rounded),
                  title: const Text('Choose from Gallery'),
                  onTap: () => _pickImage(ImageSource.gallery),
                ),
                ListTile(
                  leading: const Icon(Icons.link_rounded),
                  title: const Text('Paste Image URL'),
                  onTap: () {
                    Navigator.pop(ctx);
                    _showImageUrlDialog();
                  },
                ),
                if (_imagePath.isNotEmpty)
                  ListTile(
                    leading: const Icon(Icons.delete_outline_rounded,
                        color: Colors.red),
                    title: const Text('Remove Photo',
                        style: TextStyle(color: Colors.red)),
                    onTap: () {
                      Navigator.pop(ctx);
                      setState(() {
                        _imagePath = '';
                      });
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showImageUrlDialog() async {
    final urlController = TextEditingController(
      text: _imagePath.startsWith('http') ? _imagePath : '',
    );
    final urlFormKey = GlobalKey<FormState>();

    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Recipe Image URL'),
        content: Form(
          key: urlFormKey,
          child: TextFormField(
            controller: urlController,
            decoration: const InputDecoration(
              labelText: 'Image URL',
              hintText: 'https://example.com/photo.jpg',
            ),
            keyboardType: TextInputType.url,
            validator: RecipeValidators.validateImageUrl,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (urlFormKey.currentState!.validate()) {
                Navigator.pop(ctx, urlController.text.trim());
              }
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );

    urlController.dispose();
    if (result != null && mounted) {
      setState(() => _imagePath = result);
    }
  }

  Future<void> _saveRecipe() async {
    if (_isSaving) return;

    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fix the highlighted validation errors.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Collect valid ingredients
    final ingredients = _ingredientRows
        .map((row) => Ingredient(
              name: row.nameController.text.trim(),
              quantity: row.quantityController.text.trim(),
            ))
        .where((ing) => ing.name.isNotEmpty)
        .toList();

    if (ingredients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add at least one ingredient.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Collect valid steps
    final steps = _stepControllers
        .map((ctrl) => ctrl.text.trim())
        .where((step) => step.isNotEmpty)
        .toList();

    if (steps.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add at least one instruction step.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final currentUser = ref.read(currentUserProvider);
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please sign in first to post or update a dish.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final isEditing = widget.recipeId != null;
    final id = widget.recipeId ?? const Uuid().v4();
    final now = DateTime.now();

    final recipe = Recipe(
      id: id,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _category,
      difficulty: _difficulty,
      prepTimeMinutes: int.tryParse(_prepTimeController.text.trim()) ?? 0,
      cookTimeMinutes: int.tryParse(_cookTimeController.text.trim()) ?? 0,
      servings: int.tryParse(_servingsController.text.trim()) ?? 1,
      imagePath: _imagePath,
      ingredients: ingredients,
      steps: steps,
      isFavorite: _isFavorite,
      authorId: isEditing ? (_authorId ?? currentUser.uid) : currentUser.uid,
      authorName: isEditing
          ? (_authorName ?? currentUser.effectiveName)
          : currentUser.effectiveName,
      source: isEditing ? _source : 'community',
      createdAt: _createdAt ?? now,
      updatedAt: now,
    );

    setState(() => _isSaving = true);
    try {
      final mutationController = ref.read(recipeMutationControllerProvider);
      if (isEditing) {
        await mutationController.updateRecipe(recipe);
      } else {
        await mutationController.addRecipe(recipe);
      }

      if (mounted) {
        context.pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEditing
                  ? 'Recipe updated in Cloud Firestore!'
                  : 'New recipe saved to Cloud Firestore!',
            ),
          ),
        );
      }
    } on RecipeValidationException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message),
            backgroundColor: Colors.orange.shade800,
          ),
        );
      }
    } on FirestoreStorageException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Unexpected error saving recipe: $e'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _prepTimeController.dispose();
    _cookTimeController.dispose();
    _servingsController.dispose();
    for (final row in _ingredientRows) {
      row.dispose();
    }
    for (final ctrl in _stepControllers) {
      ctrl.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEditing = widget.recipeId != null;
    final currentUser = ref.watch(currentUserProvider);

    if (currentUser == null) {
      return Scaffold(
        appBar: AppBar(title: Text(isEditing ? 'Edit Dish' : 'Post a Dish')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.lock_person_rounded,
                  size: 64,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  'Sign In to Post Your Dish',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Create an account or sign in so your posted dishes are saved under your chef name.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.grey.shade600,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => context.push('/login'),
                  icon: const Icon(Icons.login_rounded),
                  label: const Text('Sign In'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => context.push('/register'),
                  icon: const Icon(Icons.person_add_outlined),
                  label: const Text('Create Account'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text(isEditing ? 'Edit Recipe' : 'New Recipe')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Recipe' : 'New Recipe'),
        actions: [
          TextButton.icon(
            onPressed: _isSaving ? null : _saveRecipe,
            icon: _isSaving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check_rounded),
            label: Text(
              _isSaving ? 'Saving...' : 'Save',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
          children: [
            // Image Picker Box
            _buildImagePickerBox(theme),
            const SizedBox(height: 20),

            // Recipe Title
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Recipe Title *',
                hintText: 'e.g. Grandma\'s Apple Pie',
                prefixIcon: Icon(Icons.title_rounded),
              ),
              textCapitalization: TextCapitalization.words,
              validator: RecipeValidators.validateTitle,
            ),
            const SizedBox(height: 16),

            // Description
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'Share the story, flavors, or tips...',
                alignLabelWithHint: true,
                prefixIcon: Icon(Icons.description_outlined),
              ),
              maxLines: 3,
              validator: RecipeValidators.validateDescription,
            ),
            const SizedBox(height: 20),

            // Category Selector
            Text(
              'Category',
              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: RecipeCategory.all.map((cat) {
                final isSelected = _category == cat;
                return ChoiceChip(
                  label: Text(cat),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) setState(() => _category = cat);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // Difficulty Selector
            Text(
              'Difficulty',
              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: RecipeDifficulty.all.map((diff) {
                return ButtonSegment<String>(
                  value: diff,
                  label: Text(diff),
                );
              }).toList(),
              selected: {_difficulty},
              onSelectionChanged: (selected) {
                setState(() => _difficulty = selected.first);
              },
            ),
            const SizedBox(height: 20),

            // Prep Time, Cook Time, Servings
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _prepTimeController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Prep (mins)',
                      prefixIcon: Icon(Icons.access_time_rounded),
                    ),
                    validator: (val) =>
                        RecipeValidators.validateMinutes(val, label: 'Prep'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _cookTimeController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Cook (mins)',
                      prefixIcon: Icon(Icons.cookie_outlined),
                    ),
                    validator: (val) =>
                        RecipeValidators.validateMinutes(val, label: 'Cook'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _servingsController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Servings',
                      prefixIcon: Icon(Icons.people_outline_rounded),
                    ),
                    validator: RecipeValidators.validateServings,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // Ingredients Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Ingredients',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton.icon(
                  onPressed: _addIngredientRow,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add Row'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ..._ingredientRows.asMap().entries.map((entry) {
              final index = entry.key;
              final row = entry.value;
              return IngredientInputRow(
                key: ObjectKey(row),
                quantityController: row.quantityController,
                nameController: row.nameController,
                canRemove: _ingredientRows.length > 1,
                onRemove: () => _removeIngredientRow(index),
              );
            }),
            const SizedBox(height: 28),

            // Steps Section (Reorderable)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Instructions (Reorderable)',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton.icon(
                  onPressed: _addStepRow,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add Step'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _stepControllers.length,
              onReorderItem: (oldIndex, newIndex) {
                setState(() {
                  final item = _stepControllers.removeAt(oldIndex);
                  _stepControllers.insert(newIndex, item);
                });
              },
              itemBuilder: (context, index) {
                final ctrl = _stepControllers[index];
                return Padding(
                  key: ObjectKey(ctrl),
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Reorder Drag Handle
                      ReorderableDragStartListener(
                        index: index,
                        child: Container(
                          padding: const EdgeInsets.only(top: 14, right: 8),
                          child: const Icon(Icons.drag_indicator_rounded,
                              color: Colors.grey),
                        ),
                      ),
                      // Step Number
                      Container(
                        margin: const EdgeInsets.only(top: 10, right: 8),
                        child: CircleAvatar(
                          radius: 12,
                          backgroundColor: theme.colorScheme.primaryContainer,
                          child: Text(
                            '${index + 1}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                      ),
                      // Step Input
                      Expanded(
                        child: TextFormField(
                          controller: ctrl,
                          maxLines: null,
                          decoration: InputDecoration(
                            hintText: 'Step ${index + 1} instruction...',
                            contentPadding: const EdgeInsets.all(12),
                          ),
                          validator: RecipeValidators.validateStep,
                        ),
                      ),
                      // Delete Step
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded,
                            color: Colors.redAccent),
                        onPressed: _stepControllers.length > 1
                            ? () => _removeStepRow(index)
                            : null,
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 32),

            // Submit Button
            ElevatedButton.icon(
              onPressed: _isSaving ? null : _saveRecipe,
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_rounded),
              label: Text(
                _isSaving
                    ? 'Saving to Cloud Firestore...'
                    : (isEditing ? 'Update Recipe' : 'Create Recipe'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePickerBox(ThemeData theme) {
    return GestureDetector(
      onTap: _showImagePickerModal,
      child: Container(
        height: 180,
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: theme.dividerColor.withValues(alpha: 0.2),
            style: BorderStyle.solid,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: _imagePath.isNotEmpty
            ? Stack(
                fit: StackFit.expand,
                children: [
                  RecipeImageView(
                    imagePath: _imagePath,
                    fit: BoxFit.cover,
                  ),
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.camera_alt_rounded,
                              size: 14, color: Colors.white),
                          SizedBox(width: 4),
                          Text(
                            'Change Photo',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              )
            : Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.add_photo_alternate_outlined,
                      size: 48,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tap to add recipe photo',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Camera or Gallery',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
