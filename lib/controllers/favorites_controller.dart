import 'package:flutter/foundation.dart';

import '../models/restaurant.dart';
import '../models/food_item.dart';
import '../repositories/favorites_repository.dart';

class FavoritesController extends ChangeNotifier {
  final FavoritesRepository _favoritesRepository;

  List<Restaurant> _favoriteRestaurants = [];
  List<FoodItem> _favoriteFoods = [];
  bool _isLoading = false;
  String? _error;

  FavoritesController(this._favoritesRepository);

  List<Restaurant> get favoriteRestaurants =>
      List.unmodifiable(_favoriteRestaurants);
  List<FoodItem> get favoriteFoods => List.unmodifiable(_favoriteFoods);
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadFavorites() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _favoriteRestaurants = await _favoritesRepository
          .getFavoriteRestaurants();
      _favoriteFoods = await _favoritesRepository.getFavoriteFoods();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  bool isFavorite(String id) {
    return _favoriteRestaurants.any((r) => r.id == id) ||
        _favoriteFoods.any((f) => f.id == id);
  }

  Future<void> toggleRestaurant(Restaurant restaurant) async {
    if (isFavorite(restaurant.id)) {
      _favoriteRestaurants.removeWhere((r) => r.id == restaurant.id);
    } else {
      _favoriteRestaurants.add(restaurant);
    }
    notifyListeners();
    // Fire and forget persistence
    _favoritesRepository.saveFavoriteRestaurants(_favoriteRestaurants);
  }

  Future<void> toggleFood(FoodItem food) async {
    if (isFavorite(food.id)) {
      _favoriteFoods.removeWhere((f) => f.id == food.id);
    } else {
      _favoriteFoods.add(food);
    }
    notifyListeners();
    // Fire and forget persistence
    _favoritesRepository.saveFavoriteFoods(_favoriteFoods);
  }
}
