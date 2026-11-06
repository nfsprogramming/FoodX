class FoodItem {
  final String id;
  final String restaurantId;
  final String name;
  final String description;
  final String imageUrl;
  final double price;
  final String category;
  final String dietaryInformation;
  final double rating;
  final List<String> customizationOptions;
  final bool available;

  const FoodItem({
    required this.id,
    required this.restaurantId,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.price,
    required this.category,
    required this.dietaryInformation,
    required this.rating,
    required this.customizationOptions,
    required this.available,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'restaurantId': restaurantId,
      'name': name,
      'description': description,
      'imageUrl': imageUrl,
      'price': price,
      'category': category,
      'dietaryInformation': dietaryInformation,
      'rating': rating,
      'customizationOptions': customizationOptions,
      'available': available,
    };
  }

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    return FoodItem(
      id: json['id'] as String,
      restaurantId: json['restaurantId'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      imageUrl: json['imageUrl'] as String,
      price: (json['price'] as num).toDouble(),
      category: json['category'] as String,
      dietaryInformation: json['dietaryInformation'] as String,
      rating: (json['rating'] as num).toDouble(),
      customizationOptions:
          (json['customizationOptions'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      available: json['available'] as bool? ?? true,
    );
  }
}
