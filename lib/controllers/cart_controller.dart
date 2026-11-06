import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/food_item.dart';
import '../models/coupon.dart';
import '../repositories/coupon_repository.dart';
import '../core/storage/persistence_service.dart';

class CartController extends ChangeNotifier {
  final CouponRepository _couponRepository;

  CartController(this._couponRepository);

  List<CartItem> _items = [];
  Coupon? _appliedCoupon;
  String? _couponError;
  bool _isApplyingCoupon = false;

  Future<void> loadCart() async {
    _items = await PersistenceService.getCartItems();
    _validateCoupon();
    notifyListeners();
  }

  void _saveCart() {
    PersistenceService.saveCartItems(_items);
  }

  List<CartItem> get items => List.unmodifiable(_items);
  Coupon? get appliedCoupon => _appliedCoupon;
  String? get couponError => _couponError;
  bool get isApplyingCoupon => _isApplyingCoupon;

  Future<void> applyCoupon(String code) async {
    if (code.trim().isEmpty) return;

    _isApplyingCoupon = true;
    _couponError = null;
    notifyListeners();

    final coupon = await _couponRepository.getCoupon(code);
    _isApplyingCoupon = false;

    if (coupon == null) {
      _couponError = 'Coupon not found';
      _appliedCoupon = null;
    } else if (!coupon.isActive) {
      _couponError = 'Coupon is inactive';
      _appliedCoupon = null;
    } else if (coupon.isExpired) {
      _couponError = 'This coupon has expired';
      _appliedCoupon = null;
    } else if (subtotal < coupon.minimumOrderAmount) {
      _couponError =
          'Add ₹${(coupon.minimumOrderAmount - subtotal).toInt()} more to use this coupon';
      _appliedCoupon = null;
    } else {
      _appliedCoupon = coupon;
      _couponError = null;
    }
    notifyListeners();
  }

  void removeCoupon() {
    _appliedCoupon = null;
    _couponError = null;
    notifyListeners();
  }

  void _validateCoupon() {
    if (_appliedCoupon != null) {
      if (subtotal < _appliedCoupon!.minimumOrderAmount) {
        _appliedCoupon = null;
        _couponError = null;
      }
    }
  }

  void addItem(FoodItem foodItem, {List<String> customizations = const []}) {
    final index = _items.indexWhere(
      (item) =>
          item.foodItem.id == foodItem.id &&
          listEquals(item.selectedCustomizations, customizations),
    );

    if (index != -1) {
      _items[index] = _items[index].copyWith(
        quantity: _items[index].quantity + 1,
      );
    } else {
      _items.add(
        CartItem(
          foodItem: foodItem,
          quantity: 1,
          selectedCustomizations: customizations,
        ),
      );
    }
    _validateCoupon();
    _saveCart();
    notifyListeners();
  }

  void removeItem(CartItem cartItem) {
    _items.remove(cartItem);
    _validateCoupon();
    _saveCart();
    notifyListeners();
  }

  void increaseQuantity(CartItem cartItem) {
    final index = _items.indexOf(cartItem);
    if (index != -1) {
      _items[index] = _items[index].copyWith(
        quantity: _items[index].quantity + 1,
      );
      _validateCoupon();
      _saveCart();
      notifyListeners();
    }
  }

  void decreaseQuantity(CartItem cartItem) {
    final index = _items.indexOf(cartItem);
    if (index != -1) {
      if (_items[index].quantity > 1) {
        _items[index] = _items[index].copyWith(
          quantity: _items[index].quantity - 1,
        );
      } else {
        _items.removeAt(index);
      }
      _validateCoupon();
      _saveCart();
      notifyListeners();
    }
  }

  void clearCart() {
    _items.clear();
    _validateCoupon();
    _saveCart();
    notifyListeners();
  }

  double get subtotal {
    return _items.fold(
      0.0,
      (total, item) => total + (item.foodItem.price * item.quantity),
    );
  }

  double get deliveryFee => _items.isEmpty ? 0.0 : 0.0;
  double get tax => subtotal * 0.0;

  double get discount {
    if (_appliedCoupon == null) return 0.0;

    double calcDiscount = 0.0;
    if (_appliedCoupon!.type == DiscountType.fixed) {
      calcDiscount = _appliedCoupon!.value;
    } else if (_appliedCoupon!.type == DiscountType.percentage) {
      calcDiscount = subtotal * (_appliedCoupon!.value / 100);
    }

    if (_appliedCoupon!.maximumDiscount != null &&
        calcDiscount > _appliedCoupon!.maximumDiscount!) {
      calcDiscount = _appliedCoupon!.maximumDiscount!;
    }

    if (calcDiscount > subtotal) {
      calcDiscount = subtotal;
    }
    return calcDiscount;
  }

  double get total => subtotal + deliveryFee + tax - discount;

  int get totalQuantity {
    return _items.fold(0, (total, item) => total + item.quantity);
  }
}
