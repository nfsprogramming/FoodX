enum DiscountType { fixed, percentage }

class Coupon {
  final String code;
  final DiscountType type;
  final double value;
  final double minimumOrderAmount;
  final double? maximumDiscount;
  final bool isActive;
  final DateTime? expiry;

  const Coupon({
    required this.code,
    required this.type,
    required this.value,
    this.minimumOrderAmount = 0.0,
    this.maximumDiscount,
    this.isActive = true,
    this.expiry,
  });

  bool get isExpired {
    if (expiry == null) return false;
    return DateTime.now().isAfter(expiry!);
  }
}
