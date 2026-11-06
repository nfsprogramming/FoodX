import 'package:flutter_test/flutter_test.dart';
import 'package:foodx/models/food_item.dart';
import 'package:foodx/controllers/cart_controller.dart';
import 'package:foodx/repositories/coupon_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});
  group('CartController', () {
    late CartController controller;
    late FoodItem testFood;

    setUp(() {
      controller = CartController(CouponRepository());
      testFood = const FoodItem(
        id: '1',
        restaurantId: 'r1',
        name: 'Test Food',
        description: 'Test Desc',
        imageUrl: 'url',
        price: 100.0,
        category: 'Test',
        dietaryInformation: 'None',
        rating: 4.5,
        customizationOptions: [],
        available: true,
      );
    });

    test('initial state is empty', () {
      expect(controller.items, isEmpty);
      expect(controller.subtotal, 0.0);
      expect(controller.totalQuantity, 0);
    });

    test('add item', () {
      controller.addItem(testFood);
      expect(controller.items.length, 1);
      expect(controller.items.first.quantity, 1);
      expect(controller.subtotal, 100.0);
      expect(controller.totalQuantity, 1);
    });

    test('add same item increases quantity', () {
      controller.addItem(testFood);
      controller.addItem(testFood);
      expect(controller.items.length, 1);
      expect(controller.items.first.quantity, 2);
      expect(controller.subtotal, 200.0);
    });

    test('remove item', () {
      controller.addItem(testFood);
      final item = controller.items.first;
      controller.removeItem(item);
      expect(controller.items, isEmpty);
    });

    test('increase quantity', () {
      controller.addItem(testFood);
      final item = controller.items.first;
      controller.increaseQuantity(item);
      expect(controller.items.first.quantity, 2);
    });

    test('decrease quantity', () {
      controller.addItem(testFood);
      controller.addItem(testFood);
      final item = controller.items.first;
      controller.decreaseQuantity(item);
      expect(controller.items.first.quantity, 1);
    });

    test('decrease quantity to 0 removes item', () {
      controller.addItem(testFood);
      final item = controller.items.first;
      controller.decreaseQuantity(item);
      expect(controller.items, isEmpty);
    });

    test('clear cart', () {
      controller.addItem(testFood);
      controller.clearCart();
      expect(controller.items, isEmpty);
    });
  });
}
