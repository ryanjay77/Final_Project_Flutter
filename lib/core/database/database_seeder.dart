import 'package:uuid/uuid.dart';
import '../../features/recipes/domain/models/ingredient.dart';
import '../../features/recipes/domain/models/recipe.dart';

/// Provides initial authentic Filipino sample recipes seeded on first launch.
class DatabaseSeeder {
  static const _uuid = Uuid();

  static List<Recipe> getInitialRecipes() {
    final now = DateTime.now();

    return [
      // 1. Chicken & Pork Adobo
      Recipe(
        id: _uuid.v4(),
        title: 'Classic Chicken & Pork Adobo',
        description:
            'The undisputed king of Filipino cuisine. Tender chicken cuts and pork belly braised in cane vinegar, soy sauce, crushed garlic, bay leaves, and cracked black peppercorns until deeply savory, tangy, and tender.',
        category: RecipeCategory.dinner,
        difficulty: RecipeDifficulty.easy,
        prepTimeMinutes: 15,
        cookTimeMinutes: 40,
        servings: 5,
        imagePath:
            'https://images.unsplash.com/photo-1541832676-9b763b0239ab?auto=format&fit=crop&w=1200&q=80',
        ingredients: const [
          Ingredient(name: 'Pork belly (liempo), cubed', quantity: '500g'),
          Ingredient(name: 'Chicken thighs or drumsticks', quantity: '500g'),
          Ingredient(name: 'Cane vinegar (sukang maasim)', quantity: '1/2 cup'),
          Ingredient(name: 'Soy sauce (toyo)', quantity: '1/2 cup'),
          Ingredient(name: 'Garlic cloves, crushed', quantity: '8 cloves'),
          Ingredient(name: 'Dried bay leaves (laurel)', quantity: '3 pcs'),
          Ingredient(name: 'Whole black peppercorns', quantity: '1 tbsp'),
          Ingredient(name: 'Brown sugar', quantity: '1 tbsp'),
          Ingredient(name: 'Water', quantity: '1 cup'),
          Ingredient(name: 'Cooking oil', quantity: '1 tbsp'),
        ],
        steps: const [
          'In a bowl, combine pork, chicken, soy sauce, garlic, and peppercorns. Marinate for at least 30 minutes.',
          'Heat oil in a deep pan. Sear meat pieces until lightly browned on all sides.',
          'Pour in the marinade, water, and bay leaves. Bring to a rolling boil over high heat.',
          'Lower heat to medium-low, cover, and simmer for 30 minutes until pork is tender.',
          'Pour in the cane vinegar. Do NOT stir; let it boil uncovered for 10 minutes to cook off the vinegar acidity.',
          'Stir in brown sugar to balance flavors. Simmer for 5 more minutes until sauce thickens into a glossy savory glaze.',
          'Serve hot stacked high over warm garlic rice (sinangag).',
        ],
        isFavorite: true,
        createdAt: now.subtract(const Duration(days: 7)),
        updatedAt: now.subtract(const Duration(days: 7)),
      ),

      // 2. Sinigang na Baboy
      Recipe(
        id: _uuid.v4(),
        title: 'Sinigang na Baboy (Pork Tamarind Soup)',
        description:
            'The ultimate Filipino comfort soup. Sour and savory tamarind broth infused with tender pork ribs, fresh kangkong, radish, eggplant, tomatoes, and long green chili peppers.',
        category: RecipeCategory.dinner,
        difficulty: RecipeDifficulty.medium,
        prepTimeMinutes: 20,
        cookTimeMinutes: 45,
        servings: 6,
        imagePath:
            'https://images.unsplash.com/photo-1547496502-affa22d38842?auto=format&fit=crop&w=1200&q=80',
        ingredients: const [
          Ingredient(name: 'Pork ribs or pork belly cutlets', quantity: '1 kg'),
          Ingredient(name: 'Tamarind soup base mix (sampaloc)', quantity: '1 pack (40g)'),
          Ingredient(name: 'Water or rice washing', quantity: '8 cups'),
          Ingredient(name: 'Tomatoes, quartered', quantity: '2 medium'),
          Ingredient(name: 'Red onion, wedged', quantity: '1 large'),
          Ingredient(name: 'White radish (labanos), sliced', quantity: '1 pc'),
          Ingredient(name: 'String beans (sitaw), cut to 2-inch', quantity: '1 bunch'),
          Ingredient(name: 'Eggplant (talong), sliced', quantity: '1 pc'),
          Ingredient(name: 'Water spinach (kangkong)', quantity: '1 bunch'),
          Ingredient(name: 'Green finger chilies (siling haba)', quantity: '2 pcs'),
          Ingredient(name: 'Fish sauce (patis) to taste', quantity: '2 tbsp'),
        ],
        steps: const [
          'In a large stockpot, bring water, tomatoes, and onions to a boil.',
          'Add pork ribs and fish sauce. Reduce heat to low, cover, and simmer for 40 minutes until pork is fork-tender. Skim off any top foam.',
          'Add the sliced radish (labanos) and eggplant. Cook for 5 minutes.',
          'Stir in the tamarind soup base mix until completely dissolved.',
          'Add string beans (sitaw) and green chilies (siling haba). Simmer for 3 minutes.',
          'Turn off heat. Add fresh kangkong leaves, cover pot, and let steam for 2 minutes.',
          'Serve steaming hot with white rice and patis with calamansi on the side.',
        ],
        isFavorite: true,
        createdAt: now.subtract(const Duration(days: 6)),
        updatedAt: now.subtract(const Duration(days: 6)),
      ),

      // 3. Sizzling Pork Sisig
      Recipe(
        id: _uuid.v4(),
        title: 'Sizzling Pork Sisig',
        description:
            'Authentic Kapampangan crispy minced pork seasoned with chicken liver, onions, and spicy bird\'s eye chilies, served on a smoking-hot cast iron platter with an egg and calamansi.',
        category: RecipeCategory.snacks,
        difficulty: RecipeDifficulty.medium,
        prepTimeMinutes: 20,
        cookTimeMinutes: 30,
        servings: 4,
        imagePath:
            'https://images.unsplash.com/photo-1544025162-d76694265947?auto=format&fit=crop&w=1200&q=80',
        ingredients: const [
          Ingredient(name: 'Pork belly (liempo)', quantity: '600g'),
          Ingredient(name: 'Chicken liver, pan-fried and minced', quantity: '150g'),
          Ingredient(name: 'Red onions, finely minced', quantity: '1 large'),
          Ingredient(name: 'Bird\'s eye chilies (siling labuyo)', quantity: '3 pcs'),
          Ingredient(name: 'Fresh calamansi, halved', quantity: '4 pcs'),
          Ingredient(name: 'Mayonnaise (creamy style)', quantity: '3 tbsp'),
          Ingredient(name: 'Liquid seasoning (Knorr)', quantity: '1.5 tbsp'),
          Ingredient(name: 'Butter or margarine', quantity: '2 tbsp'),
          Ingredient(name: 'Fresh raw egg', quantity: '1'),
        ],
        steps: const [
          'Boil pork belly in salted water for 30 minutes until tender. Drain and dry thoroughly.',
          'Grill or pan-fry pork belly until golden brown and very crispy on the skin side.',
          'Finely mince the crispy pork and cooked chicken liver into small pieces.',
          'In a bowl, mix chopped pork, chicken liver, minced onions, chili peppers, liquid seasoning, and mayonnaise.',
          'Heat a cast-iron sizzling plate until smoking hot. Melt butter on the platter.',
          'Pour sisig onto the platter. Crack an egg on top and serve sizzling with fresh calamansi.',
        ],
        isFavorite: true,
        createdAt: now.subtract(const Duration(days: 5)),
        updatedAt: now.subtract(const Duration(days: 5)),
      ),

      // 4. Special Halo-Halo
      Recipe(
        id: _uuid.v4(),
        title: 'Special Halo-Halo Supreme',
        description:
            'The pride of Philippine desserts: towering glass of finely shaved ice, sweet beans, nata de coco, macapuno, langka, and sago, crowned with rich leche flan, ube halaya, and ube ice cream.',
        category: RecipeCategory.dessert,
        difficulty: RecipeDifficulty.easy,
        prepTimeMinutes: 15,
        cookTimeMinutes: 0,
        servings: 2,
        imagePath:
            'https://images.unsplash.com/photo-1563805042-7684c019e1cb?auto=format&fit=crop&w=1200&q=80',
        ingredients: const [
          Ingredient(name: 'Finely shaved ice', quantity: '2 cups'),
          Ingredient(name: 'Sweetened red beans & garbanzos', quantity: '4 tbsp'),
          Ingredient(name: 'Nata de coco & kaong', quantity: '4 tbsp'),
          Ingredient(name: 'Sweet macapuno strips', quantity: '2 tbsp'),
          Ingredient(name: 'Jackfruit strips (langka)', quantity: '2 tbsp'),
          Ingredient(name: 'Sago pearls & gulaman jelly', quantity: '4 tbsp'),
          Ingredient(name: 'Evaporated milk', quantity: '1/2 cup'),
          Ingredient(name: 'Leche flan slice', quantity: '2 slices'),
          Ingredient(name: 'Ube halaya jam', quantity: '2 tbsp'),
          Ingredient(name: 'Ube ice cream', quantity: '2 scoops'),
          Ingredient(name: 'Toasted pinipig crisps', quantity: '1 tbsp'),
        ],
        steps: const [
          'Layer sweet beans, nata de coco, kaong, sago, and macapuno at the bottom of tall dessert glasses.',
          'Add sweet langka strips and a spoonful of rich ube halaya.',
          'Pack finely shaved ice up to the glass rim.',
          'Pour chilled evaporated milk generously over the shaved ice.',
          'Top with a slice of creamy leche flan and a scoop of ube ice cream.',
          'Sprinkle toasted pinipig on top and serve immediately with a long spoon.',
        ],
        isFavorite: true,
        createdAt: now.subtract(const Duration(days: 4)),
        updatedAt: now.subtract(const Duration(days: 4)),
      ),

      // 5. Classic Tapsilog
      Recipe(
        id: _uuid.v4(),
        title: 'Classic Tapsilog (Beef Tapa, Sinangag & Egg)',
        description:
            'The iconic Filipino power breakfast. Thinly sliced beef tapa cured in sweet-garlic marinade, served with golden garlic fried rice (sinangag), sunny-side-up egg (itlog), and spicy vinegar.',
        category: RecipeCategory.breakfast,
        difficulty: RecipeDifficulty.easy,
        prepTimeMinutes: 15,
        cookTimeMinutes: 15,
        servings: 2,
        imagePath:
            'https://images.unsplash.com/photo-1600891964599-f61ba0e24092?auto=format&fit=crop&w=1200&q=80',
        ingredients: const [
          Ingredient(name: 'Beef sirloin, thinly sliced', quantity: '400g'),
          Ingredient(name: 'Soy sauce', quantity: '3 tbsp'),
          Ingredient(name: 'Calamansi juice or lemon', quantity: '2 tbsp'),
          Ingredient(name: 'Minced garlic for marinade', quantity: '5 cloves'),
          Ingredient(name: 'Brown sugar', quantity: '2 tbsp'),
          Ingredient(name: 'Black pepper', quantity: '1 tsp'),
          Ingredient(name: 'Day-old cooked white rice', quantity: '3 cups'),
          Ingredient(name: 'Fried garlic chips (for rice)', quantity: '4 cloves'),
          Ingredient(name: 'Eggs for sunny-side-up', quantity: '2'),
          Ingredient(name: 'Spiced cane vinegar (for dip)', quantity: '1/4 cup'),
        ],
        steps: const [
          'Marinate beef slices in soy sauce, calamansi juice, minced garlic, brown sugar, and black pepper for at least 30 minutes.',
          'Simmer beef with marinade in a skillet with 1/4 cup water until liquid evaporates, then fry in rendered oil until caramelized.',
          'In another pan, sauté garlic until golden, add day-old rice, season with salt, and toss over high heat for sinangag.',
          'Fry eggs sunny-side-up until whites are crispy and yolks runny.',
          'Plate beef tapa with garlic rice and egg. Serve with spicy garlic cane vinegar.',
        ],
        isFavorite: true,
        createdAt: now.subtract(const Duration(days: 3)),
        updatedAt: now.subtract(const Duration(days: 3)),
      ),

      // 6. Bistek Tagalog
      Recipe(
        id: _uuid.v4(),
        title: 'Bistek Tagalog (Filipino Beef Steak)',
        description:
            'Tender thin beef slices marinated in soy sauce and fresh calamansi juice, braised into a savory-tangy sauce and smothered with sweet onion rings.',
        category: RecipeCategory.lunch,
        difficulty: RecipeDifficulty.easy,
        prepTimeMinutes: 15,
        cookTimeMinutes: 20,
        servings: 4,
        imagePath:
            'https://images.unsplash.com/photo-1544025162-d76694265947?auto=format&fit=crop&w=1200&q=80',
        ingredients: const [
          Ingredient(name: 'Beef sirloin, thinly sliced', quantity: '500g'),
          Ingredient(name: 'Calamansi juice', quantity: '1/4 cup'),
          Ingredient(name: 'Soy sauce (toyo)', quantity: '1/4 cup'),
          Ingredient(name: 'Garlic, minced', quantity: '4 cloves'),
          Ingredient(name: 'White/Yellow onions, cut into rings', quantity: '2 large'),
          Ingredient(name: 'Cooking oil', quantity: '3 tbsp'),
          Ingredient(name: 'Ground black pepper', quantity: '1 tsp'),
          Ingredient(name: 'Water or beef stock', quantity: '1/2 cup'),
        ],
        steps: const [
          'Marinate beef in calamansi juice, soy sauce, garlic, and black pepper for 30 minutes.',
          'In a pan with 1 tbsp oil, quickly sauté half of the onion rings for 1 minute until crisp-tender. Remove for garnish.',
          'Add remaining oil, sear beef slices in batches for 2 minutes per side.',
          'Pour in the reserved marinade and 1/2 cup water. Simmer on low for 15 minutes until beef is tender.',
          'Toss in raw onion rings, cook for 2 minutes, then top with the reserved sautéed onions.',
          'Serve with warm rice.',
        ],
        isFavorite: false,
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now.subtract(const Duration(days: 2)),
      ),

      // 7. Tortang Talong
      Recipe(
        id: _uuid.v4(),
        title: 'Crispy Tortang Talong (Eggplant Omelet)',
        description:
            'Smoky flame-charred whole eggplants flattened, coated in seasoned beaten eggs, and fried until golden brown with lacey crispy edges. Best with banana ketchup!',
        category: RecipeCategory.lunch,
        difficulty: RecipeDifficulty.easy,
        prepTimeMinutes: 15,
        cookTimeMinutes: 10,
        servings: 3,
        imagePath:
            'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?auto=format&fit=crop&w=1200&q=80',
        ingredients: const [
          Ingredient(name: 'Long purple eggplants (talong)', quantity: '3 pcs'),
          Ingredient(name: 'Eggs, beaten', quantity: '3 large'),
          Ingredient(name: 'Salt and black pepper', quantity: 'To taste'),
          Ingredient(name: 'Cooking oil', quantity: '4 tbsp'),
          Ingredient(name: 'Sweet banana ketchup (for dip)', quantity: 'For serving'),
        ],
        steps: const [
          'Roast eggplants directly over gas flame until skin is completely charred and black.',
          'Peel off the burnt skin carefully, leaving the stem intact.',
          'Flatten the peeled eggplant flesh on a plate using a fork.',
          'Beat eggs with salt and pepper in a shallow bowl.',
          'Holding the stem, dip eggplant into beaten egg, then fry in hot oil for 3-4 minutes per side until golden.',
          'Serve hot with steamed rice and sweet banana ketchup.',
        ],
        isFavorite: false,
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),

      // 8. Mango Sago Cooler
      Recipe(
        id: _uuid.v4(),
        title: 'Creamy Mango Sago Cooler',
        description:
            'Refreshing tropical beverage loaded with golden sweet Philippine Carabao mango chunks, chewy sago pearls, evaporated milk, and sweet cream over crushed ice.',
        category: RecipeCategory.drinks,
        difficulty: RecipeDifficulty.easy,
        prepTimeMinutes: 10,
        cookTimeMinutes: 10,
        servings: 4,
        imagePath:
            'https://images.unsplash.com/photo-1551024709-8f23befc6f87?auto=format&fit=crop&w=1200&q=80',
        ingredients: const [
          Ingredient(name: 'Ripe Philippine mangoes, diced', quantity: '3 large'),
          Ingredient(name: 'Cooked sago pearls (tapioca)', quantity: '1 cup'),
          Ingredient(name: 'Evaporated milk', quantity: '1 can (370ml)'),
          Ingredient(name: 'Condensed milk', quantity: '1/2 cup'),
          Ingredient(name: 'Coconut milk or cream', quantity: '1/2 cup'),
          Ingredient(name: 'Crushed ice', quantity: 'For glasses'),
        ],
        steps: const [
          'Puree half of the diced mangoes with coconut milk until smooth.',
          'Whisk mango puree, evaporated milk, and condensed milk in a pitcher.',
          'Stir in the cooked sago pearls and remaining diced fresh mango cubes.',
          'Pour into tall glasses over crushed ice and enjoy chilled.',
        ],
        isFavorite: true,
        createdAt: now,
        updatedAt: now,
      ),
    ]
        .map((r) => r.copyWith(
              source: 'chef_seed',
              authorName: 'Kusina Classics',
            ))
        .toList();
  }
}
