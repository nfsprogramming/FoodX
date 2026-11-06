import 'package:flutter_test/flutter_test.dart';
import 'package:foodx/repositories/order_repository.dart';
import 'package:foodx/controllers/order_controller.dart';

void main() {
  group('OrderController', () {
    late OrderController controller;
    late OrderRepository repo;

    setUp(() {
      repo = OrderRepository();
      controller = OrderController(repo);
    });

    test('initial state is empty', () {
      expect(controller.orderHistory, isEmpty);
      expect(controller.activeOrder, isNull);
      expect(controller.isLoading, isFalse);
      expect(controller.error, isNull);
    });

    test('load orders empty', () async {
      await controller.loadOrders();
      expect(controller.orderHistory, isEmpty);
      expect(controller.isLoading, isFalse);
    });
  });
}
