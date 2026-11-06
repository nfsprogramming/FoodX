import 'package:flutter_test/flutter_test.dart';
import 'package:foodx/models/restaurant.dart';
import 'package:foodx/repositories/favorites_repository.dart';
import 'package:foodx/controllers/favorites_controller.dart';

import 'package:foodx/repositories/restaurant_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('FavoritesController', () {
    late FavoritesController controller;
    late FavoritesRepository repo;
    late Restaurant testRestaurant;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      repo = FavoritesRepository(RestaurantRepository());
      controller = FavoritesController(repo);
      testRestaurant = const Restaurant(
        id: '1',
        name: 'Test',
        imageUrl: '',
        cuisine: '',
        rating: 4.5,
        reviewCount: 10,
        deliveryTime: '',
        distance: '',
        priceRange: '',
        isOpen: true,
        offers: [],
        categories: [],
        menu: [],
      );
    });

    test('initial state', () {
      expect(controller.favoriteRestaurants, isEmpty);
      expect(controller.isLoading, isFalse);
    });

    test('toggle favorite', () async {
      await controller.toggleRestaurant(testRestaurant);
      expect(controller.isFavorite(testRestaurant.id), isTrue);

      await controller.toggleRestaurant(testRestaurant);
      expect(controller.isFavorite(testRestaurant.id), isFalse);
    });
  });
}
