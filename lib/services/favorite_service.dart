import 'package:flutter/foundation.dart';
import '../models/meal.dart';

class FavoriteService extends ChangeNotifier {
  FavoriteService._internal();

  static final FavoriteService instance = FavoriteService._internal();

  final List<Meal> _favorites = [];

  List<Meal> get favorites => List.unmodifiable(_favorites);

  bool isFavorite(Meal meal) {
    return _favorites.any((m) => m.idMeal == meal.idMeal);
  }

  void toggleFavorite(Meal meal) {
    final index = _favorites.indexWhere((m) => m.idMeal == meal.idMeal);
    if (index >= 0) {
      _favorites.removeAt(index);
    } else {
      _favorites.add(meal);
    }
    notifyListeners();
  }
}


