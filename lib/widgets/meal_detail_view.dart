import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/meal_detail.dart';

class MealDetailView extends StatelessWidget {
  final MealDetail meal;

  const MealDetailView({super.key, required this.meal});

  Future<void> _openYoutube(BuildContext context, String url) async {
    var opened = false;
    try {
      opened = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
    } on Exception {
      opened = false;
    }

    if (!opened && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not open the video')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final youtubeUrl = meal.youtubeUrl;

    return ListView(
      children: [
        Image.network(
          meal.imageUrl,
          height: 280,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) =>
              const SizedBox(height: 280, child: Icon(Icons.broken_image)),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(meal.name, style: textTheme.headlineSmall),
              if (youtubeUrl != null) ...[
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => _openYoutube(context, youtubeUrl),
                  icon: const Icon(Icons.play_circle_outline),
                  label: const Text('Watch on YouTube'),
                ),
              ],
              const SizedBox(height: 24),
              Text('Ingredients', style: textTheme.titleLarge),
              const SizedBox(height: 8),
              for (final ingredient in meal.ingredients)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(child: Text(ingredient.name)),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          ingredient.measure,
                          textAlign: TextAlign.end,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 24),
              Text('Instructions', style: textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(meal.instructions, style: textTheme.bodyLarge),
            ],
          ),
        ),
      ],
    );
  }
}
