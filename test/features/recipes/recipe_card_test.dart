import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_book_app/features/recipes/domain/models/ingredient.dart';
import 'package:recipe_book_app/features/recipes/domain/models/recipe.dart';
import 'package:recipe_book_app/features/recipes/presentation/widgets/recipe_card.dart';

void main() {
  final testRecipe = Recipe(
    id: 'pizza-101',
    title: 'Homemade Margherita Pizza',
    description: 'Crispy dough with san marzano sauce, fresh mozzarella, and basil.',
    category: RecipeCategory.dinner,
    difficulty: RecipeDifficulty.medium,
    prepTimeMinutes: 20,
    cookTimeMinutes: 10,
    servings: 3,
    imagePath: '',
    ingredients: const [
      Ingredient(name: 'Pizza dough', quantity: '1 ball'),
      Ingredient(name: 'Mozzarella', quantity: '200g'),
    ],
    steps: const [
      'Stretch dough on parchment paper.',
      'Bake at 250°C for 10 minutes.',
    ],
    isFavorite: false,
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  );

  Widget createWidgetUnderTest({
    required Recipe recipe,
    required VoidCallback onTap,
    required VoidCallback onFavoriteToggle,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: RecipeCard(
          recipe: recipe,
          onTap: onTap,
          onFavoriteToggle: onFavoriteToggle,
        ),
      ),
    );
  }

  group('RecipeCard Widget Tests', () {
    testWidgets('displays title, category, cooking time, and difficulty badge',
        (tester) async {
      await tester.pumpWidget(
        createWidgetUnderTest(
          recipe: testRecipe,
          onTap: () {},
          onFavoriteToggle: () {},
        ),
      );

      // Verify recipe title is displayed
      expect(find.text('Homemade Margherita Pizza'), findsOneWidget);

      // Verify category chip is displayed
      expect(find.text('Dinner'), findsOneWidget);

      // Verify difficulty is displayed
      expect(find.text('Medium'), findsOneWidget);

      // Verify total cooking time is formatted correctly (20 + 10 = 30 mins)
      expect(find.text('30 mins'), findsOneWidget);
    });

    testWidgets('triggers onTap callback when card is tapped', (tester) async {
      bool tapped = false;

      await tester.pumpWidget(
        createWidgetUnderTest(
          recipe: testRecipe,
          onTap: () => tapped = true,
          onFavoriteToggle: () {},
        ),
      );

      await tester.tap(find.text('Homemade Margherita Pizza'));
      await tester.pumpAndSettle();

      expect(tapped, isTrue);
    });

    testWidgets('triggers onFavoriteToggle when heart icon button is pressed',
        (tester) async {
      bool favoriteToggled = false;

      await tester.pumpWidget(
        createWidgetUnderTest(
          recipe: testRecipe,
          onTap: () {},
          onFavoriteToggle: () => favoriteToggled = true,
        ),
      );

      final favoriteBtnFinder =
          find.byKey(Key('favorite_button_${testRecipe.id}'));
      expect(favoriteBtnFinder, findsOneWidget);

      await tester.tap(favoriteBtnFinder);
      await tester.pumpAndSettle();

      expect(favoriteToggled, isTrue);
    });

    testWidgets('displays filled heart icon when isFavorite is true',
        (tester) async {
      final favoriteRecipe = testRecipe.copyWith(isFavorite: true);

      await tester.pumpWidget(
        createWidgetUnderTest(
          recipe: favoriteRecipe,
          onTap: () {},
          onFavoriteToggle: () {},
        ),
      );

      expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
    });
  });
}

