import 'package:material_ui/material_ui.dart';

import '../models/meal_detail.dart';
import '../services/api_service.dart';
import '../widgets/meal_detail_view.dart';

class MealDetailScreen extends StatefulWidget {
  final String mealId;

  const MealDetailScreen({super.key, required this.mealId});

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final ApiService _apiService = ApiService();

  late Future<MealDetail> _mealFuture;

  @override
  void initState() {
    super.initState();
    _mealFuture = _apiService.getMealById(widget.mealId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recipe')),
      body: FutureBuilder<MealDetail>(
        future: _mealFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text('Could not load the recipe'));
          }

          return MealDetailView(meal: snapshot.data!);
        },
      ),
    );
  }
}
