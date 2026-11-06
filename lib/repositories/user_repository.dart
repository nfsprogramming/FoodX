import 'package:firebase_auth/firebase_auth.dart' as firebase;

import '../models/user.dart';
import '../models/address.dart';
import '../models/payment_method.dart';

class UserRepository {
  Future<User?> getCurrentUser() async {
    final firebaseUser = firebase.FirebaseAuth.instance.currentUser;
    if (firebaseUser != null) {
      return User(
        id: firebaseUser.uid,
        name: firebaseUser.displayName ?? 'User',
        email: firebaseUser.email ?? '',
        avatarUrl: firebaseUser.photoURL ?? '',
        savedAddresses: [
          Address(
            id: 'addr-home-1',
            label: 'Home',
            recipientName: firebaseUser.displayName ?? 'User',
            phone: '+91 9876543210',
            addressLine1: '12, Example Street',
            city: 'Coimbatore',
            state: 'Tamil Nadu',
            postalCode: '641001',
            isDefault: true,
          ),
        ],
        savedPaymentMethods: [
          const PaymentMethod(
            id: 'pm-upi-1',
            type: PaymentMethodType.upi,
            displayName: 'UPI',
            maskedDetails: 'user@upi',
            isDefault: true,
          ),
          const PaymentMethod(
            id: 'pm-card-1',
            type: PaymentMethodType.card,
            displayName: 'Visa',
            maskedDetails: '•••• 4821',
          ),
          const PaymentMethod(
            id: 'pm-cod-1',
            type: PaymentMethodType.cashOnDelivery,
            displayName: 'Cash on Delivery',
            maskedDetails: 'Pay with cash at doorstep',
          ),
        ],
      );
    }
    return null;
  }
}
