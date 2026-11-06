import '../models/order.dart';

class OrderRepository {
  final List<Order> _orders = [];

  Future<List<Order>> getOrderHistory() async {
    final history = List<Order>.from(_orders);
    history.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return history;
  }

  Future<Order?> getOrder(String id) async {
    try {
      return _orders.firstWhere((o) => o.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<Order> createOrder(Order order) async {
    _orders.add(order);
    return order;
  }
}
