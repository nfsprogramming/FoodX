import 'cart_item.dart';
import 'restaurant.dart';

enum OrderStatus {
  confirmed,
  preparing,
  ready,
  pickedUp,
  onTheWay,
  arriving,
  delivered,
  cancelled,
}

class Order {
  final String id;
  final Restaurant restaurant;
  final List<CartItem> items;
  final String address;
  final String paymentInformation;
  final double subtotal;
  final double deliveryFee;
  final double tax;
  final double discount;
  final double total;
  final OrderStatus status;
  final DateTime createdAt;
  final DateTime estimatedDeliveryTime;

  const Order({
    required this.id,
    required this.restaurant,
    required this.items,
    required this.address,
    required this.paymentInformation,
    required this.subtotal,
    required this.deliveryFee,
    required this.tax,
    required this.discount,
    required this.total,
    required this.status,
    required this.createdAt,
    required this.estimatedDeliveryTime,
  });
}
