import 'food_item.dart';

class Restaurant {
  final String id;
  final String name;
  final String imageUrl;
  final String cuisine;
  final double rating;
  final int reviewCount;
  final String deliveryTime;
  final String distance;
  final String priceRange;
  final bool isOpen;
  final List<String> offers;
  final List<String> categories;
  final List<FoodItem> menu;

  const Restaurant({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.cuisine,
    required this.rating,
    required this.reviewCount,
    required this.deliveryTime,
    required this.distance,
    required this.priceRange,
    required this.isOpen,
    required this.offers,
    required this.categories,
    required this.menu,
  });
}
