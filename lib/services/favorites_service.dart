import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/meal.dart';

class FavoritesService extends ChangeNotifier {
  FavoritesService._();

  static final FavoritesService instance = FavoritesService._();

  CollectionReference<Map<String, dynamic>>? _collection;
  List<Meal> _favorites = [];

  List<Meal> get favorites => _favorites;

  bool isFavorite(String mealId) => _favorites.any((meal) => meal.id == mealId);

  Future<void> init() async {
    try {
      final auth = FirebaseAuth.instance;
      if (auth.currentUser == null) {
        await auth.signInAnonymously();
      }

      final collection = FirebaseFirestore.instance
          .collection('users')
          .doc(auth.currentUser!.uid)
          .collection('favorites');
      _collection = collection;

      collection.orderBy('strMeal').snapshots().listen(
            (snapshot) {
          _favorites = snapshot.docs
              .map((doc) => Meal.fromJson(doc.data()))
              .toList();
          notifyListeners();
        },
        onError: (Object error) =>
            debugPrint('Could not load favorites: $error'),
      );
    } on FirebaseException catch (error) {
      debugPrint('Could not sign in to Firebase: $error');
    }
  }

  Future<void> toggleFavorite(Meal meal) async {
    if (_collection == null) {
      await init();
    }

    final document = _collection?.doc(meal.id);
    if (document == null) return;

    try {
      if (isFavorite(meal.id)) {
        await document.delete();
      } else {
        await document.set(meal.toJson());
      }
    } on FirebaseException catch (error) {
      debugPrint('Could not save favorite: $error');
    }
  }
}