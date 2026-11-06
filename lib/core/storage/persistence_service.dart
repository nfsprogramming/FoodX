import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/cart_item.dart';

class PersistenceService {
  static const String _kIsFirstLaunch = 'isFirstLaunch';

  static Future<bool> isFirstLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    // Default to true if not set
    return prefs.getBool(_kIsFirstLaunch) ?? true;
  }

  static Future<void> setFirstLaunchCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kIsFirstLaunch, false);
  }

  static const String _kFavoriteRestaurants = 'favoriteRestaurants';
  static const String _kFavoriteFoods = 'favoriteFoods';

  static Future<List<String>> getFavoriteRestaurantIds() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_kFavoriteRestaurants) ?? [];
  }

  static Future<void> saveFavoriteRestaurantIds(List<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_kFavoriteRestaurants, ids);
  }

  static Future<List<String>> getFavoriteFoodIds() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_kFavoriteFoods) ?? [];
  }

  static Future<void> saveFavoriteFoodIds(List<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_kFavoriteFoods, ids);
  }

  static const String _kRecentSearches = 'recentSearches';

  static Future<List<String>> getRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_kRecentSearches) ?? [];
  }

  static Future<void> saveRecentSearches(List<String> queries) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_kRecentSearches, queries);
  }

  static const String _kCartItems = 'cartItems';

  static Future<List<CartItem>> getCartItems() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(_kCartItems) ?? [];

    final items = <CartItem>[];
    for (final jsonStr in jsonList) {
      try {
        final Map<String, dynamic> jsonMap = jsonDecode(jsonStr);
        items.add(CartItem.fromJson(jsonMap));
      } catch (e) {
        // Skip corrupt items safely
        debugPrint('Error restoring cart item: $e');
      }
    }
    return items;
  }

  static Future<void> saveCartItems(List<CartItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = items.map((e) => jsonEncode(e.toJson())).toList();
    await prefs.setStringList(_kCartItems, jsonList);
  }
}
