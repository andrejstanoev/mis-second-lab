import 'package:material_ui/material_ui.dart';

import '../services/favorites_service.dart';
import '../widgets/meal_grid.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favorite recipes')),
      body: ListenableBuilder(
        listenable: FavoritesService.instance,
        builder: (context, child) {
          final meals = FavoritesService.instance.favorites;

          if (meals.isEmpty) {
            return const Center(child: Text('No favorite recipes yet'));
          }

          return MealGrid(meals: meals);
        },
      ),
    );
  }
}
