import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fridge_buddy/models/ingredient_model.dart';
import '../services/fridge_service.dart';
import '../services/recipe_service.dart';
import '../models/recipe_model.dart';
import 'recipe_detail_screen.dart';
import '../l10n/app_localizations.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class RecipesScreen extends StatefulWidget {
  const RecipesScreen({super.key});

  @override
  _RecipesScreenState createState() => _RecipesScreenState();
}

class _RecipesScreenState extends State<RecipesScreen> {
  final FridgeService _fridgeService = FridgeService();
  final RecipeService _recipeService = RecipeService();
  List<Recipe> _recipes = [];
  List<Recipe> _filteredRecipes = [];
  bool _isLoading = true;
  String _errorMessage = '';
  final List<String> _sections = ['fridge', 'freezer'];
  final TextEditingController _searchController = TextEditingController();
  bool _translationLimitReached = false;

  // Manual dictionary for common Croatian-to-English translations
  final Map<String, String> croatianToEnglishDictionary = {
    'jagode': 'strawberries',
    'sir': 'cheese',
    'mlijeko': 'milk',
    'voda': 'water',
    'kruh': 'bread',
    'jaja': 'eggs',
    'maslac': 'butter',
    'piletina': 'chicken',
    'govedina': 'beef',
    'svinjetina': 'pork',
    'riba': 'fish',
    'krumpir': 'potato',
    'luk': 'onion',
  };

  @override
  void initState() {
    super.initState();
    _fetchRecipes();
    _searchController.addListener(_filterRecipes);
  }

  Future<void> _fetchRecipes() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
      _recipes = [];
      _filteredRecipes = [];
      _translationLimitReached = false;
    });

    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) {
        setState(() => _errorMessage = AppLocalizations.translate('userNotAuthenticated', context) ?? 'User not authenticated.');
        return;
      }

      final Set<String> allIngredients = {};
      for (final section in _sections) {
        final snapshot = await _fridgeService.fridgeCollection
            .doc(userId)
            .collection(section)
            .get();
        for (final doc in snapshot.docs) {
          final ingredient = Ingredient.fromJson(doc.data());
          allIngredients.add(ingredient.name.toLowerCase());
        }
      }
      print('Fridge ingredients: $allIngredients'); // Debug log

      // Translate Croatian ingredients to English if the app locale is 'hr' before querying
      final locale = Localizations.localeOf(context).languageCode;
      final Map<String, String> translatedIngredients = {};
      final prefs = await SharedPreferences.getInstance();
      if (locale == 'hr') {
        print('Translating ingredients from Croatian to English for querying');
        final translationFutures = allIngredients.map((ingredient) async {
          // Check cache first
          final cachedTranslation = prefs.getString('translation_$ingredient');
          if (cachedTranslation != null) {
            translatedIngredients[ingredient] = cachedTranslation;
            print('Retrieved cached translation for $ingredient: $cachedTranslation');
            return;
          }

          // Try dictionary
          final dictionaryTranslation = croatianToEnglishDictionary[ingredient];
          if (dictionaryTranslation != null) {
            translatedIngredients[ingredient] = dictionaryTranslation;
            prefs.setString('translation_$ingredient', dictionaryTranslation);
            print('Translated $ingredient to $dictionaryTranslation (dictionary)');
            return;
          }

          // Fallback to MyMemory API with delay
          await Future.delayed(const Duration(milliseconds: 200)); // Spread out requests
          try {
            final response = await http.get(
              Uri.parse('https://api.mymemory.translated.net/get?q=${Uri.encodeComponent(ingredient)}&langpair=hr|en'),
            );
            print('Translation response for $ingredient: status ${response.statusCode}');
            if (response.statusCode == 200) {
              final data = jsonDecode(response.body);
              if (data['responseStatus'] == 200) {
                final translated = data['responseData']['translatedText'] as String;
                translatedIngredients[ingredient] = translated;
                prefs.setString('translation_$ingredient', translated);
                print('Translated $ingredient to $translated');
              } else if (data['responseStatus'] == 429) {
                print('Translation failed for $ingredient: Rate limit exceeded');
                _translationLimitReached = true;
                translatedIngredients[ingredient] = ingredient; // Fallback
              } else {
                print('Translation failed for $ingredient: ${data['responseDetails']}');
                translatedIngredients[ingredient] = ingredient; // Fallback
              }
            } else {
              print('Translation failed for $ingredient: ${response.body}');
              translatedIngredients[ingredient] = ingredient; // Fallback
            }
          } catch (e) {
            print('Translation error for $ingredient: $e');
            translatedIngredients[ingredient] = ingredient; // Fallback
          }
        });
        await Future.wait(translationFutures);
      }

      final Map<String, Recipe> uniqueRecipes = {};
      for (final ingredient in allIngredients) {
        final queryIngredient = locale == 'hr' ? (translatedIngredients[ingredient] ?? ingredient) : ingredient;
        print('Querying with ingredient: $queryIngredient'); // Ensure this log appears
        final recipes = await _recipeService.fetchRecipesByIngredient(queryIngredient);
        print('Fetched ${recipes.length} recipes for $queryIngredient'); // Debug log
        for (final recipe in recipes) {
          // Use 'any' to include recipes with at least one matching ingredient
          final recipeIngredients = recipe.ingredients.map((i) => i.toLowerCase().replaceAll(RegExp(r'\s*\(.*\)$'), '')).toSet();
          // Remove measures (e.g., "(1 cup)") from ingredients for matching
          if (allIngredients.any((fridgeIngredient) {
            final fridgeQuery = locale == 'hr'
                ? (translatedIngredients[fridgeIngredient] ?? fridgeIngredient)
                : fridgeIngredient;
            return recipeIngredients.contains(fridgeQuery.toLowerCase());
          })) {
            print('Matched recipe ${recipe.name} with ingredients: ${recipe.ingredients}');
            uniqueRecipes[recipe.id] = recipe;
          }
        }
      }

      // Translate all recipes based on the current locale
      final targetLanguage = locale == 'hr' ? 'hr' : 'en';
      print('Translating recipes for locale: $locale, target: $targetLanguage');
      final translationFutures = uniqueRecipes.values.map((recipe) async {
        try {
          await recipe.translateRecipe(targetLanguage, context);
        } catch (e) {
          print('Translation failed for recipe ${recipe.id}: $e'); // Enhanced error logging
        }
      });
      await Future.wait(translationFutures);

      print('Set state with ${uniqueRecipes.length} recipes'); // Debug log
      setState(() {
        _recipes = uniqueRecipes.values.toList();
        _filteredRecipes = List.from(_recipes); // Ensure _filteredRecipes is initialized with all recipes
        _isLoading = false;
        if (_translationLimitReached) {
          _errorMessage = AppLocalizations.translate('translationLimitReached', context) ??
              'Translation limit reached, using limited dictionary or original names.';
        }
      });
    } catch (e) {
      setState(() {
        _errorMessage = AppLocalizations.translate('failedToLoadRecipes', context) ?? 'Failed to load recipes: $e';
        _isLoading = false;
      });
    }
  }

  void _filterRecipes() {
    final query = _searchController.text.toLowerCase();
    print('Filtering recipes with query: "$query"'); // Debug log
    setState(() {
      if (query.isEmpty) {
        _filteredRecipes = List.from(_recipes); // Show all recipes if search is empty
      } else {
        _filteredRecipes = _recipes.where((recipe) {
          final translatedName = recipe.translatedName ?? recipe.name;
          final translatedIngredients = recipe.translatedIngredients ?? recipe.ingredients;
          return translatedName.toLowerCase().contains(query) ||
              translatedIngredients.any((ingredient) => ingredient.toLowerCase().contains(query));
        }).toList();
      }
    });
    print('Filtered recipes count: ${_filteredRecipes.length}'); // Debug log
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    await _fetchRecipes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: AppLocalizations.translate('searchRecipes', context)!,
            hintStyle: const TextStyle(color: Colors.white70),
            border: InputBorder.none,
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, color: Colors.white),
                    onPressed: () {
                      _searchController.clear();
                      _filterRecipes();
                    },
                  )
                : null,
          ),
          style: const TextStyle(color: Colors.white),
          cursorColor: Colors.white,
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage.isNotEmpty
              ? Center(child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(_errorMessage),
                    const SizedBox(height: 10),
                    if (_translationLimitReached)
                      const Text('Please try again after the limit resets or add English names.', style: TextStyle(fontSize: 12)),
                  ],
                ))
              : RefreshIndicator(
                  onRefresh: _onRefresh,
                  child: ListView.builder(
                    itemCount: _filteredRecipes.length,
                    itemBuilder: (context, index) {
                      final recipe = _filteredRecipes[index];
                      print('Rendering recipe: ${recipe.name}, translatedName: ${recipe.translatedName}, ingredients: ${recipe.ingredients}, translatedIngredients: ${recipe.translatedIngredients}'); 
                      return ListTile(
                        leading: Image.network(recipe.thumbnailUrl, width: 50, height: 50),
                        title: Text(recipe.translatedName ?? recipe.name),
                        subtitle: Text((recipe.translatedIngredients ?? recipe.ingredients).join(', ')),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => RecipeDetailScreen(recipe: recipe), // Pass the recipe object
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
    );
  }
}