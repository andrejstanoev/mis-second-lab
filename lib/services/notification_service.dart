import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:material_ui/material_ui.dart';

import '../screens/random_meal_screen.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  Future<void> init() async {
    final messaging = FirebaseMessaging.instance;

    FirebaseMessaging.onMessageOpenedApp.listen((message) => _openRandomMeal());
    FirebaseMessaging.onMessage.listen(_showInApp);
    messaging.onRegistered.listen(
          (installationId) => debugPrint('Installation ID: $installationId'),
      onError: (Object error) =>
          debugPrint('Could not register for notifications: $error'),
    );

    final initialMessage = await messaging.getInitialMessage();
    if (initialMessage != null) {
      _openRandomMeal();
    }

    try {
      await messaging.requestPermission();
      await messaging.register();
    } on FirebaseException catch (error) {
      debugPrint('Could not set up notifications: $error');
    }
  }

  void _openRandomMeal() {
    navigatorKey.currentState?.push(
      MaterialPageRoute<void>(builder: (context) => const RandomMealScreen()),
    );
  }

  void _showInApp(RemoteMessage message) {
    final context = navigatorKey.currentContext;
    final notification = message.notification;
    if (context == null || notification == null) return;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(notification.title ?? 'Recipe of the day'),
        content: Text(notification.body ?? ''),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Later'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              _openRandomMeal();
            },
            child: const Text('Show recipe'),
          ),
        ],
      ),
    );
  }
}
