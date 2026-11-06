import 'package:flutter/foundation.dart';

import '../models/restaurant.dart';
import '../repositories/restaurant_repository.dart';

class RestaurantController extends ChangeNotifier {
  final RestaurantRepository _repository;

  List<Restaurant> _restaurants = [];
  bool _isLoading = false;
  String? _error;

  RestaurantController(this._repository);

  List<Restaurant> get restaurants => List.unmodifiable(_restaurants);
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadRestaurants() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _restaurants = await _repository.getRestaurants();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Helper getters for Home Screen categories
  List<Restaurant> get recommended => _restaurants;
  List<Restaurant> get popular => _restaurants;
  List<Restaurant> get nearby => _restaurants;
  List<Restaurant> get trending => _restaurants;
}
