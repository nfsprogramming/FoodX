import 'food_item.dart';

class CartItem {
  final FoodItem foodItem;
  final int quantity;
  final List<String> selectedCustomizations;

  const CartItem({
    required this.foodItem,
    required this.quantity,
    required this.selectedCustomizations,
  });

  CartItem copyWith({
    FoodItem? foodItem,
    int? quantity,
    List<String>? selectedCustomizations,
  }) {
    return CartItem(
      foodItem: foodItem ?? this.foodItem,
      quantity: quantity ?? this.quantity,
      selectedCustomizations:
          selectedCustomizations ?? this.selectedCustomizations,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'foodItem': foodItem.toJson(),
      'quantity': quantity,
      'selectedCustomizations': selectedCustomizations,
    };
  }

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      foodItem: FoodItem.fromJson(json['foodItem'] as Map<String, dynamic>),
      quantity: json['quantity'] as int,
      selectedCustomizations:
          (json['selectedCustomizations'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
    );
  }
}
