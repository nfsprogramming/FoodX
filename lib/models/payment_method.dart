enum PaymentMethodType { upi, card, cashOnDelivery, wallet }

class PaymentMethod {
  final String id;
  final PaymentMethodType type;
  final String displayName;
  final String maskedDetails;
  final bool isDefault;

  const PaymentMethod({
    required this.id,
    required this.type,
    required this.displayName,
    required this.maskedDetails,
    this.isDefault = false,
  });

  factory PaymentMethod.fromJson(Map<String, dynamic> json) {
    return PaymentMethod(
      id: json['id'] as String,
      type: PaymentMethodType.values.firstWhere((e) => e.name == json['type']),
      displayName: json['displayName'] as String,
      maskedDetails: json['maskedDetails'] as String,
      isDefault: json['isDefault'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'displayName': displayName,
      'maskedDetails': maskedDetails,
      'isDefault': isDefault,
    };
  }

  PaymentMethod copyWith({
    String? id,
    PaymentMethodType? type,
    String? displayName,
    String? maskedDetails,
    bool? isDefault,
  }) {
    return PaymentMethod(
      id: id ?? this.id,
      type: type ?? this.type,
      displayName: displayName ?? this.displayName,
      maskedDetails: maskedDetails ?? this.maskedDetails,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}
