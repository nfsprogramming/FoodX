import '../models/restaurant.dart';
import '../models/food_item.dart';
import '../core/storage/persistence_service.dart';
import 'restaurant_repository.dart';

class FavoritesRepository {
  final RestaurantRepository _restaurantRepository;
  FavoritesRepository(this._restaurantRepository);

  Future<List<Restaurant>> getFavoriteRestaurants() async {
    final ids = await PersistenceService.getFavoriteRestaurantIds();
    if (ids.isEmpty) return [];

    final all = await _restaurantRepository.getRestaurants();
    // Assuming searchRepository.searchRestaurants('') returns some more, but _restaurantRepository gets most

    return all.where((r) => ids.contains(r.id)).toSet().toList();
  }

  Future<List<FoodItem>> getFavoriteFoods() async {
    final ids = await PersistenceService.getFavoriteFoodIds();
    if (ids.isEmpty) return [];

    final allRestaurants = await _restaurantRepository.getRestaurants();
    final allFoods = allRestaurants.expand((r) => r.menu).toList();

    return allFoods.where((f) => ids.contains(f.id)).toSet().toList();
  }

  Future<void> saveFavoriteRestaurants(List<Restaurant> restaurants) async {
    final ids = restaurants.map((r) => r.id).toList();
    await PersistenceService.saveFavoriteRestaurantIds(ids);
  }

  Future<void> saveFavoriteFoods(List<FoodItem> foods) async {
    final ids = foods.map((f) => f.id).toList();
    await PersistenceService.saveFavoriteFoodIds(ids);
  }
}
