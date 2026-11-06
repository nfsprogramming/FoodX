import '../models/coupon.dart';

/// Development data source for coupons.
/// Can be replaced with real backend calls in production.
class CouponRepository {
  final List<Coupon> _mockCoupons = [
    Coupon(
      code: 'FOODX50',
      type: DiscountType.fixed,
      value: 50.0,
      minimumOrderAmount: 200.0,
    ),
    Coupon(
      code: 'WELCOME10',
      type: DiscountType.percentage,
      value: 10.0,
      minimumOrderAmount: 0.0,
      maximumDiscount: 100.0,
    ),
    Coupon(
      code: 'EXPIRED',
      type: DiscountType.fixed,
      value: 100.0,
      expiry: DateTime.now().subtract(const Duration(days: 1)),
    ),
    Coupon(
      code: 'INACTIVE',
      type: DiscountType.fixed,
      value: 100.0,
      isActive: false,
    ),
  ];

  Future<Coupon?> getCoupon(String code) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 600));
    final normalizedCode = code.trim().toUpperCase();

    try {
      return _mockCoupons.firstWhere(
        (coupon) => coupon.code.toUpperCase() == normalizedCode,
      );
    } catch (_) {
      return null;
    }
  }
}
