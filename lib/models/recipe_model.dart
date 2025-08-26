import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class Recipe {
  final String id;
  final String name;
  final String thumbnailUrl;
  final List<String> ingredients;
  final String instructions;
  String? translatedName;
  List<String>? translatedIngredients;
  String? translatedInstructions;

  Recipe({
    required this.id,
    required this.name,
    required this.thumbnailUrl,
    required this.ingredients,
    required this.instructions,
    this.translatedName,
    this.translatedIngredients,
    this.translatedInstructions,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    final List<String> ingredients = [];
    for (int i = 1; i <= 20; i++) {
      final ingredient = json['strIngredient$i'] as String?;
      final measure = json['strMeasure$i'] as String?;
      if (ingredient != null && ingredient.isNotEmpty) {
        ingredients.add('$ingredient${measure != null && measure.isNotEmpty ? ' ($measure)' : ''}'.trim());
      }
    }
    return Recipe(
      id: json['idMeal'] as String,
      name: json['strMeal'] as String,
      thumbnailUrl: json['strMealThumb'] as String,
      ingredients: ingredients,
      instructions: json['strInstructions'] as String? ?? '',
    );
  }

  Future<void> translateRecipe(String targetLanguage, BuildContext context) async {
    final sourceLanguage = Localizations.localeOf(context).languageCode == 'hr' ? 'en' : 'hr';
    if (targetLanguage != sourceLanguage) {
      try {
        final nameResponse = await http.get(
          Uri.parse('https://api.mymemory.translated.net/get?q=${Uri.encodeComponent(name)}&langpair=$sourceLanguage|$targetLanguage'),
        );
        if (nameResponse.statusCode == 200) {
          final nameData = jsonDecode(nameResponse.body);
          if (nameData['responseStatus'] == 200) {
            translatedName = nameData['responseData']['translatedText'] as String;
            print('Translated name: $name -> $translatedName');
          }
        }

        translatedIngredients = await Future.wait(ingredients.map((ingredient) async {
          final ingResponse = await http.get(
            Uri.parse('https://api.mymemory.translated.net/get?q=${Uri.encodeComponent(ingredient)}&langpair=$sourceLanguage|$targetLanguage'),
          );
          if (ingResponse.statusCode == 200) {
            final ingData = jsonDecode(ingResponse.body);
            if (ingData['responseStatus'] == 200) {
              return ingData['responseData']['translatedText'] as String;
            }
          }
          return ingredient; 
        }));
        print('Translated ingredients: ${ingredients.join(', ')} -> ${translatedIngredients?.join(', ')}');

        if (instructions.isNotEmpty) {
          const maxLength = 500; 
          List<String> chunks = [];
          for (int i = 0; i < instructions.length; i += maxLength) {
            chunks.add(instructions.substring(i, i + maxLength > instructions.length ? instructions.length : i + maxLength));
          }
          translatedInstructions = (await Future.wait(chunks.map((chunk) async {
            final instrResponse = await http.get(
              Uri.parse('https://api.mymemory.translated.net/get?q=${Uri.encodeComponent(chunk)}&langpair=$sourceLanguage|$targetLanguage'),
            );
            if (instrResponse.statusCode == 200) {
              final instrData = jsonDecode(instrResponse.body);
              print('Instructions chunk response: ${instrResponse.statusCode}, data: $instrData'); // Debug log
              if (instrData['responseStatus'] == 200) {
                return instrData['responseData']['translatedText'] as String;
              }
            }
            return chunk; 
          }))).join(' ');
          print('Translated instructions: $instructions -> $translatedInstructions');
        }
      } catch (e) {
        print('Translation error for recipe $id: $e');
        translatedName = name; 
        translatedIngredients = ingredients; 
        translatedInstructions = instructions; 
      }
    } else {
      translatedName = name;
      translatedIngredients = ingredients;
      translatedInstructions = instructions;
    }
  }
}