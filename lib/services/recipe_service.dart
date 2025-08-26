import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/recipe_model.dart';

class RecipeService {
  static const String baseUrl = 'https://www.themealdb.com/api/json/v1/1/';

  Future<List<Recipe>> fetchRecipesByIngredient(String ingredient) async {
    final queryUrl = '$baseUrl/filter.php?i=${Uri.encodeComponent(ingredient)}';
    print('Querying URL: $queryUrl'); // Debug log for the exact URL
    final response = await http.get(Uri.parse(queryUrl));
    print('Response status: ${response.statusCode}, body: ${response.body}'); // Debug log for response
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final meals = data['meals'] as List<dynamic>? ?? [];
      print('Number of meals returned by API: ${meals.length}'); // Debug log for meal count
      final List<String> mealIds = meals.map((meal) => meal['idMeal'] as String).toList();
      final recipes = await _fetchMealDetails(mealIds);
      // Local fallback filter if API doesn't filter
      return recipes.where((recipe) {
        final recipeIngredients = recipe.ingredients.map((i) => i.toLowerCase().replaceAll(RegExp(r'\s*\(.*\)$'), '')).toSet();
        return recipeIngredients.contains(ingredient.toLowerCase());
      }).toList();
    } else {
      print('Failed to fetch recipes for $ingredient: ${response.statusCode} - ${response.body}');
      return [];
    }
  }

  // Fetch detailed meal info for multiple IDs, optimized with parallel requests
  Future<List<Recipe>> _fetchMealDetails(List<String> mealIds) async {
    final List<Recipe> recipes = [];
    print('Fetching details for ${mealIds.length} meal IDs'); // Debug log
    final fetchFutures = mealIds.map((id) async {
      final response = await http.get(Uri.parse('$baseUrl/lookup.php?i=$id'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final meal = data['meals'][0] as Map<String, dynamic>;
        return Recipe.fromJson(meal);
      }
      return null;
    });
    final results = await Future.wait(fetchFutures);
    recipes.addAll(results.whereType<Recipe>());
    return recipes;
  }

  Future<Recipe> fetchRecipeDetail(String mealId) async {
    final response = await http.get(Uri.parse('$baseUrl/lookup.php?i=$mealId'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final meals = data['meals'] as List<dynamic>?;
      if (meals != null && meals.isNotEmpty) {
        return Recipe.fromJson(meals[0] as Map<String, dynamic>);
      }
    }
    throw Exception('Failed to load recipe details for $mealId');
  }
}