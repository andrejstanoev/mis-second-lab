import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';
import '../models/meal_detail.dart';

class ApiService {
  static const String _baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  Future<List<Category>> getCategories() async {
    final response = await http.get(Uri.parse('$_baseUrl/categories.php'));

    if (response.statusCode != 200) {
      throw Exception('Failed to load categories');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final items = data['categories'] as List<dynamic>;

    return items
        .map((item) => Category.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<Meal>> getMealsByCategory(String category) async {
    final items = await _getMealItems('filter.php', {'c': category});
    return items.map(Meal.fromJson).toList();
  }

  Future<List<Meal>> searchMeals(String query, String category) async {
    final items = await _getMealItems('search.php', {'s': query});
    return items
        .where((item) => item['strCategory'] == category)
        .map(Meal.fromJson)
        .toList();
  }

  Future<MealDetail> getMealById(String id) async {
    final items = await _getMealItems('lookup.php', {'i': id});

    if (items.isEmpty) {
      throw Exception('Recipe not found');
    }

    return MealDetail.fromJson(items.first);
  }

  Future<MealDetail> getRandomMeal() async {
    final items = await _getMealItems('random.php');

    if (items.isEmpty) {
      throw Exception('Recipe not found');
    }

    return MealDetail.fromJson(items.first);
  }

  Future<List<Map<String, dynamic>>> _getMealItems(
    String endpoint, [
    Map<String, String>? parameters,
  ]) async {
    final uri = Uri.parse('$_baseUrl/$endpoint')
        .replace(queryParameters: parameters);
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Failed to load meals');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final items = data['meals'] as List<dynamic>? ?? [];
    return items.cast<Map<String, dynamic>>();
  }
}
