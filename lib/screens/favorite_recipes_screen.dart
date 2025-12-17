import 'package:flutter/material.dart';
import '../services/favorite_service.dart';
import '../widgets/meal_card.dart';
import '../models/meal.dart';
import '../services/meal_service.dart';
import 'recipe_detail_screen.dart';

class FavoriteRecipesScreen extends StatefulWidget {
  const FavoriteRecipesScreen({super.key});

  @override
  State<FavoriteRecipesScreen> createState() => _FavoriteRecipesScreenState();
}

class _FavoriteRecipesScreenState extends State<FavoriteRecipesScreen> {
  final FavoriteService _favoriteService = FavoriteService.instance;
  final MealService _mealService = MealService();

  @override
  void initState() {
    super.initState();
    _favoriteService.addListener(_onFavoritesChanged);
  }

  @override
  void dispose() {
    _favoriteService.removeListener(_onFavoritesChanged);
    super.dispose();
  }

  void _onFavoritesChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _openRecipeDetail(Meal meal) async {
    final recipe = await _mealService.getRecipeById(meal.idMeal);
    if (recipe != null && mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => RecipeDetailScreen(recipe: recipe),
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to load recipe details')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final favorites = _favoriteService.favorites;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorite Recipes'),
      ),
      body: favorites.isEmpty
          ? const Center(
              child: Text('No favorite recipes yet.\nAdd some from the recipes list!',
                  textAlign: TextAlign.center),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.75,
              ),
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final meal = favorites[index];
                return MealCard(
                  meal: meal,
                  onTap: () => _openRecipeDetail(meal),
                  showFavoriteButton: false,
                );
              },
            ),
    );
  }
}


