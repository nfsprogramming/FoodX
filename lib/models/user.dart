import 'address.dart';
import 'payment_method.dart';

class User {
  final String id;
  final String name;
  final String email;
  final String avatarUrl;
  final List<Address> savedAddresses;
  final List<PaymentMethod> savedPaymentMethods;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.avatarUrl,
    required this.savedAddresses,
    required this.savedPaymentMethods,
  });
}
