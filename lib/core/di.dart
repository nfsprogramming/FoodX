import 'package:flutter/material.dart' hide SearchController;

import '../repositories/restaurant_repository.dart';
import '../repositories/user_repository.dart';
import '../repositories/search_repository.dart';
import '../repositories/favorites_repository.dart';
import '../repositories/order_repository.dart';
import '../repositories/coupon_repository.dart';
import '../repositories/settings_repository.dart';

import '../controllers/restaurant_controller.dart';
import '../controllers/user_controller.dart';
import '../controllers/search_controller.dart';
import '../controllers/favorites_controller.dart';
import '../controllers/cart_controller.dart';
import '../controllers/order_controller.dart';
import '../controllers/settings_controller.dart';

import 'package:shared_preferences/shared_preferences.dart';

class DI {
  static final DI _instance = DI._internal();
  factory DI() => _instance;
  DI._internal();

  // Repositories
  late final RestaurantRepository restaurantRepository;
  late final UserRepository userRepository;
  late final SearchRepository searchRepository;
  late final FavoritesRepository favoritesRepository;
  late final OrderRepository orderRepository;
  late final CouponRepository couponRepository;
  late final SettingsRepository settingsRepository;

  // Controllers
  late final RestaurantController restaurantController;
  late final UserController userController;
  late final SearchController searchController;
  late final FavoritesController favoritesController;
  late final CartController cartController;
  late final OrderController orderController;
  late final SettingsController settingsController;

  // UI Keys
  final cartBagKey = GlobalKey();

  void init(SharedPreferences prefs) {
    restaurantRepository = RestaurantRepository();
    userRepository = UserRepository();
    searchRepository = SearchRepository(restaurantRepository);
    favoritesRepository = FavoritesRepository(restaurantRepository);
    orderRepository = OrderRepository();
    couponRepository = CouponRepository();
    settingsRepository = SettingsRepository(prefs);

    restaurantController = RestaurantController(restaurantRepository);
    userController = UserController(userRepository);
    searchController = SearchController(searchRepository);
    favoritesController = FavoritesController(favoritesRepository);
    cartController = CartController(couponRepository);
    orderController = OrderController(orderRepository);
    settingsController = SettingsController(settingsRepository);

    // Initial load
    favoritesController.loadFavorites();
    cartController.loadCart();
  }
}

final di = DI();
