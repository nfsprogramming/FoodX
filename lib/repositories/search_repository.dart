import '../models/restaurant.dart';
import '../models/food_item.dart';
import 'restaurant_repository.dart';

class SearchRepository {
  final RestaurantRepository _restaurantRepository;

  SearchRepository(this._restaurantRepository);

  Future<List<Restaurant>> searchRestaurants(String query) async {
    // delay for realism
    await Future.delayed(const Duration(milliseconds: 300));
    final restaurants = await _restaurantRepository.getRestaurants();
    final lowerQuery = query.toLowerCase();

    return restaurants.where((r) {
      return r.name.toLowerCase().contains(lowerQuery) ||
          r.cuisine.toLowerCase().contains(lowerQuery) ||
          r.categories.any((cat) => cat.toLowerCase().contains(lowerQuery));
    }).toList();
  }

  Future<List<FoodItem>> searchFoodItems(String query) async {
    // delay for realism
    await Future.delayed(const Duration(milliseconds: 300));
    final restaurants = await _restaurantRepository.getRestaurants();
    final lowerQuery = query.toLowerCase();

    final List<FoodItem> items = [];
    for (final restaurant in restaurants) {
      for (final item in restaurant.menu) {
        if (item.name.toLowerCase().contains(lowerQuery) ||
            item.description.toLowerCase().contains(lowerQuery)) {
          items.add(item);
        }
      }
    }
    return items;
  }
}
