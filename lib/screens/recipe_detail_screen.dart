import 'package:flutter/material.dart';
import '../services/recipe_service.dart';
import '../models/recipe_model.dart';
import '../l10n/app_localizations.dart';

class RecipeDetailScreen extends StatefulWidget {
  final Recipe? recipe; // Accept the recipe object
  final String? mealId; // Keep for fallback if recipe is null

  const RecipeDetailScreen({super.key, this.recipe, this.mealId});

  @override
  _RecipeDetailScreenState createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  late Future<Recipe> _recipeFuture;
  final RecipeService _recipeService = RecipeService();

  @override
  void initState() {
    super.initState();
    _recipeFuture = widget.recipe != null
        ? Future.value(widget.recipe!) // Use passed recipe if available
        : _recipeService.fetchRecipeDetail(widget.mealId!); // Fetch if no recipe passed
    if (widget.recipe != null) {
      _translateRecipeIfNeeded();
    }
  }

  Future<void> _translateRecipeIfNeeded() async {
    if (widget.recipe != null && (widget.recipe!.translatedName == null || widget.recipe!.translatedIngredients == null || widget.recipe!.translatedInstructions == null)) {
      await widget.recipe!.translateRecipe(Localizations.localeOf(context).languageCode, context);
      setState(() {}); // Refresh UI if translation updates
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.translate('recipeDetails', context) ?? 'Recipe Details'),
      ),
      body: FutureBuilder<Recipe>(
        future: _recipeFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (snapshot.hasData) {
            final recipe = snapshot.data!;
            print('Detail recipe: ${recipe.name}, translatedName: ${recipe.translatedName}, instructions: ${recipe.instructions}, translatedInstructions: ${recipe.translatedInstructions}'); // Debug log
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Image.network(recipe.thumbnailUrl),
                  const SizedBox(height: 16),
                  Text(
                    recipe.translatedName ?? recipe.name,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    AppLocalizations.translate('ingredients', context) ?? 'Ingredients',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  ...((recipe.translatedIngredients ?? recipe.ingredients).map((ingredient) => Text('• $ingredient')).toList()),
                  const SizedBox(height: 16),
                  Text(
                    AppLocalizations.translate('instructions', context) ?? 'Instructions',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  Text(recipe.translatedInstructions ?? recipe.instructions), // Ensure fallback is clear
                ],
              ),
            );
          }
          return const Center(child: Text('No data available'));
        },
      ),
    );
  }
}