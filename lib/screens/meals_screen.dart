import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:second_lab/widgets/meal_grid.dart';

import '../models/meal.dart';
import '../services/api_service.dart';

class MealsScreen extends StatefulWidget {
  final String category;

  const MealsScreen({super.key, required this.category});

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  final ApiService _apiService = ApiService();

  late Future<List<Meal>> _mealsFuture;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _mealsFuture = _apiService.getMealsByCategory(widget.category);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      final query = value.trim();
      setState(() {
        _mealsFuture = query.isEmpty
            ? _apiService.getMealsByCategory(widget.category)
            : _apiService.searchMeals(query, widget.category);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.category)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search meals',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: _onSearchChanged,
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Meal>>(
              future: _mealsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return const Center(child: Text('Could not load meals'));
                }

                final meals = snapshot.data!;

                if (meals.isEmpty) {
                  return const Center(child: Text('No meals found'));
                }

                return MealGrid(meals: meals);
              },
            ),
          ),
        ],
      ),
    );
  }
}
