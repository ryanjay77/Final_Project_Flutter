import 'package:flutter/material.dart';

/// Top search bar with integrated clear and filter trigger button.
class RecipeSearchBar extends StatefulWidget {
  final String initialQuery;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onFilterTap;
  final bool hasActiveFilters;

  const RecipeSearchBar({
    super.key,
    required this.initialQuery,
    required this.onQueryChanged,
    required this.onFilterTap,
    this.hasActiveFilters = false,
  });

  @override
  State<RecipeSearchBar> createState() => _RecipeSearchBarState();
}

class _RecipeSearchBarState extends State<RecipeSearchBar> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery);
  }

  @override
  void didUpdateWidget(covariant RecipeSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialQuery != _controller.text) {
      _controller.text = widget.initialQuery;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            decoration: InputDecoration(
              hintText: 'Search title or ingredients...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _controller.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded, size: 20),
                      onPressed: () {
                        _controller.clear();
                        widget.onQueryChanged('');
                        setState(() {});
                      },
                    )
                  : null,
            ),
            onChanged: (value) {
              setState(() {});
              widget.onQueryChanged(value);
            },
          ),
        ),
        const SizedBox(width: 8),
        // Filter BottomSheet Button with Badge
        IconButton.filledTonal(
          onPressed: widget.onFilterTap,
          style: IconButton.styleFrom(
            backgroundColor: widget.hasActiveFilters
                ? theme.colorScheme.primary
                : theme.colorScheme.surfaceContainerHighest,
            foregroundColor: widget.hasActiveFilters
                ? Colors.white
                : theme.colorScheme.onSurfaceVariant,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          icon: const Icon(Icons.tune_rounded),
          tooltip: 'Filters',
        ),
      ],
    );
  }
}

