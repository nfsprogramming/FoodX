import 'package:flutter/foundation.dart';

import '../models/order.dart';
import '../repositories/order_repository.dart';

class OrderController extends ChangeNotifier {
  final OrderRepository _orderRepository;

  List<Order> _orderHistory = [];
  Order? _activeOrder;
  bool _isLoading = false;
  String? _error;

  OrderController(this._orderRepository);

  List<Order> get orderHistory => List.unmodifiable(_orderHistory);
  Order? get activeOrder => _activeOrder;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadOrders() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _orderHistory = await _orderRepository.getOrderHistory();
      // Assume the most recent order is active if it's not delivered or cancelled
      if (_orderHistory.isNotEmpty) {
        final lastOrder = _orderHistory.first;
        if (lastOrder.status != OrderStatus.delivered &&
            lastOrder.status != OrderStatus.cancelled) {
          _activeOrder = lastOrder;
        }
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createOrder(Order order) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _activeOrder = await _orderRepository.createOrder(order);
      await loadOrders(); // Refresh history
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }
}
