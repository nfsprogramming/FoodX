import 'package:flutter/foundation.dart';

import '../models/restaurant.dart';
import '../models/food_item.dart';
import '../repositories/search_repository.dart';
import '../core/storage/persistence_service.dart';

class SearchController extends ChangeNotifier {
  final SearchRepository _repository;

  List<Restaurant> _restaurantResults = [];
  List<FoodItem> _foodResults = [];
  List<Restaurant> _allRestaurantResults = [];
  List<FoodItem> _allFoodResults = [];
  List<String> _recentSearches = [];
  final List<String> _activeFilters = [];

  bool _isLoading = false;
  String? _error;
  String _currentQuery = '';

  SearchController(this._repository) {
    _loadRecentSearches();
  }

  List<Restaurant> get restaurantResults =>
      List.unmodifiable(_restaurantResults);
  List<FoodItem> get foodResults => List.unmodifiable(_foodResults);
  List<String> get recentSearches => List.unmodifiable(_recentSearches);
  List<String> get activeFilters => List.unmodifiable(_activeFilters);

  bool get isLoading => _isLoading;
  String? get error => _error;
  String get currentQuery => _currentQuery;

  Future<void> _loadRecentSearches() async {
    _recentSearches = await PersistenceService.getRecentSearches();
    notifyListeners();
  }

  Future<void> _addRecentSearch(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    _recentSearches.remove(trimmed);
    _recentSearches.insert(0, trimmed);
    if (_recentSearches.length > 10) {
      _recentSearches = _recentSearches.sublist(0, 10);
    }
    await PersistenceService.saveRecentSearches(_recentSearches);
    notifyListeners();
  }

  Future<void> removeRecentSearch(String query) async {
    _recentSearches.remove(query);
    await PersistenceService.saveRecentSearches(_recentSearches);
    notifyListeners();
  }

  Future<void> clearRecentSearches() async {
    _recentSearches.clear();
    await PersistenceService.saveRecentSearches(_recentSearches);
    notifyListeners();
  }

  Future<void> search(String query) async {
    if (query.trim().isEmpty) {
      _restaurantResults = [];
      _foodResults = [];
      _currentQuery = '';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    _currentQuery = query;
    notifyListeners();

    _addRecentSearch(query);

    try {
      final results = await Future.wait([
        _repository.searchRestaurants(query),
        _repository.searchFoodItems(query),
      ]);

      _allRestaurantResults = results[0] as List<Restaurant>;
      _allFoodResults = results[1] as List<FoodItem>;
      _applyFilters();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void toggleFilter(String filter) {
    if (_activeFilters.contains(filter)) {
      _activeFilters.remove(filter);
    } else {
      _activeFilters.add(filter);
    }
    _applyFilters();
    notifyListeners();
  }

  void clearFilters() {
    _activeFilters.clear();
    _applyFilters();
    notifyListeners();
  }

  void _applyFilters() {
    if (_activeFilters.isEmpty) {
      _restaurantResults = List.from(_allRestaurantResults);
      _foodResults = List.from(_allFoodResults);
      return;
    }

    _restaurantResults = _allRestaurantResults.where((r) {
      if (_activeFilters.contains('Rating 4.0+') && r.rating < 4.0) {
        return false;
      }
      if (_activeFilters.contains('Under 30 min') &&
          !r.deliveryTime.contains('20') &&
          !r.deliveryTime.contains('15') &&
          !r.deliveryTime.contains('25') &&
          !r.deliveryTime.contains('30')) {
        return false;
      }
      if (_activeFilters.contains('Veg') &&
          !r.categories.map((c) => c.toLowerCase()).contains('veg') &&
          !r.cuisine.toLowerCase().contains('veg')) {
        return false;
      }
      return true;
    }).toList();

    _foodResults = _allFoodResults.where((f) {
      if (_activeFilters.contains('Veg') &&
          !f.category.toLowerCase().contains('veg') &&
          !f.description.toLowerCase().contains('veg')) {
        return false;
      }
      return true;
    }).toList();
  }

  void clearSearch() {
    _restaurantResults = [];
    _foodResults = [];
    _allRestaurantResults = [];
    _allFoodResults = [];
    _currentQuery = '';
    _error = null;
    notifyListeners();
  }
}
