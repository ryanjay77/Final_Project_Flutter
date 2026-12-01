import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/recipes/presentation/screens/add_edit_recipe_screen.dart';
import '../../features/recipes/presentation/screens/cooking_mode_screen.dart';
import '../../features/recipes/presentation/screens/explore_api_recipes_screen.dart';
import '../../features/recipes/presentation/screens/favorites_screen.dart';
import '../../features/recipes/presentation/screens/home_screen.dart';
import '../../features/recipes/presentation/screens/recipe_details_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'root');

/// Central GoRouter configuration providing tab shell navigation and detail routes.
final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/',
  routes: [
    // Bottom Navigation Bar Shell
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return ScaffoldWithNavBar(navigationShell: navigationShell);
      },
      branches: [
        // Tab 0: Home Feed
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),

        // Tab 1: Favorites
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/favorites',
              builder: (context, state) => const FavoritesScreen(),
            ),
          ],
        ),

        // Tab 2: Settings
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/settings',
              builder: (context, state) => const SettingsScreen(),
            ),
          ],
        ),
      ],
    ),

    // Sub-routes pushed on top of root navigator
    GoRoute(
      path: '/recipe/add',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const AddEditRecipeScreen(),
    ),
    GoRoute(
      path: '/recipe/edit/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return AddEditRecipeScreen(recipeId: id);
      },
    ),
    GoRoute(
      path: '/recipe/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return RecipeDetailsScreen(recipeId: id);
      },
    ),
    GoRoute(
      path: '/recipe/:id/cook',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return CookingModeScreen(recipeId: id);
      },
    ),
    GoRoute(
      path: '/explore-api',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const ExploreApiRecipesScreen(),
    ),
  ],
);

/// Shell wrapper widget providing persistent bottom navigation bar.
class ScaffoldWithNavBar extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const ScaffoldWithNavBar({
    super.key,
    required this.navigationShell,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (int index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.restaurant_outlined),
            selectedIcon: Icon(Icons.restaurant_rounded),
            label: 'Recipes',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border_rounded),
            selectedIcon: Icon(Icons.favorite_rounded),
            label: 'Favorites',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
