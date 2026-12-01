import 'package:flutter/material.dart';
import '../../../../core/utils/recipe_validators.dart';

/// Dynamic editable row for adding or modifying an ingredient in the form.
class IngredientInputRow extends StatelessWidget {
  final TextEditingController quantityController;
  final TextEditingController nameController;
  final VoidCallback onRemove;
  final bool canRemove;

  const IngredientInputRow({
    super.key,
    required this.quantityController,
    required this.nameController,
    required this.onRemove,
    this.canRemove = true,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Quantity Input (e.g., "2 cups", "1 tbsp")
          SizedBox(
            width: 100,
            child: TextFormField(
              controller: quantityController,
              decoration: const InputDecoration(
                hintText: 'Qty (opt)',
                contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 12),
              ),
              textInputAction: TextInputAction.next,
              validator: RecipeValidators.validateIngredientQuantity,
            ),
          ),
          const SizedBox(width: 8),
          // Ingredient Name Input
          Expanded(
            child: TextFormField(
              controller: nameController,
              decoration: const InputDecoration(
                hintText: 'Ingredient name (e.g. Flour)',
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
              textInputAction: TextInputAction.next,
              validator: RecipeValidators.validateIngredientName,
            ),
          ),
          const SizedBox(width: 4),
          // Delete row button
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
            onPressed: canRemove ? onRemove : null,
            tooltip: 'Remove ingredient',
          ),
        ],
      ),
    );
  }
}

