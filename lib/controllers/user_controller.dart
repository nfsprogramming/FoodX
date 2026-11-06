import 'package:firebase_auth/firebase_auth.dart' as firebase;
import 'package:google_sign_in/google_sign_in.dart' as google;
import 'package:flutter/foundation.dart';

import '../models/user.dart';
import '../models/address.dart';
import '../models/payment_method.dart';
import '../repositories/user_repository.dart';

class UserController extends ChangeNotifier {
  final UserRepository _userRepository;

  User? _currentUser;
  bool _isLoading = false;
  String? _error;

  Address? _selectedAddress;
  PaymentMethod? _selectedPaymentMethod;

  UserController(this._userRepository);

  User? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Address? get selectedAddress => _selectedAddress;
  PaymentMethod? get selectedPaymentMethod => _selectedPaymentMethod;

  String? _currentLocation;
  String? get currentLocation => _currentLocation;
  bool _isDetectingLocation = false;
  bool get isDetectingLocation => _isDetectingLocation;

  Future<void> loadCurrentUser() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _currentUser = await _userRepository.getCurrentUser();
      _initializeSelectedAddress();
      _initializeSelectedPaymentMethod();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _initializeSelectedAddress() {
    if (_currentUser != null && _currentUser!.savedAddresses.isNotEmpty) {
      // First try to select the default
      _selectedAddress = _currentUser!.savedAddresses.firstWhere(
        (a) => a.isDefault,
        orElse: () => _currentUser!.savedAddresses.first,
      );
    } else {
      _selectedAddress = null;
    }
  }

  void _initializeSelectedPaymentMethod() {
    if (_currentUser != null && _currentUser!.savedPaymentMethods.isNotEmpty) {
      _selectedPaymentMethod = _currentUser!.savedPaymentMethods.firstWhere(
        (p) => p.isDefault,
        orElse: () => _currentUser!.savedPaymentMethods.first,
      );
    } else {
      _selectedPaymentMethod = null;
    }
  }

  void selectAddress(Address address) {
    if (_currentUser?.savedAddresses.any((a) => a.id == address.id) ?? false) {
      _selectedAddress = address;
      notifyListeners();
    }
  }

  void selectPaymentMethod(PaymentMethod method) {
    if (_currentUser?.savedPaymentMethods.any((p) => p.id == method.id) ??
        false) {
      _selectedPaymentMethod = method;
      notifyListeners();
    }
  }

  void addAddress(Address address) {
    if (_currentUser == null) return;

    final updatedAddresses = List<Address>.from(_currentUser!.savedAddresses);

    // Handle default status
    if (address.isDefault) {
      for (var i = 0; i < updatedAddresses.length; i++) {
        if (updatedAddresses[i].isDefault) {
          updatedAddresses[i] = updatedAddresses[i].copyWith(isDefault: false);
        }
      }
    } else if (updatedAddresses.isEmpty) {
      // If first address, make it default
      address = address.copyWith(isDefault: true);
    }

    updatedAddresses.add(address);
    _updateAddresses(updatedAddresses);
  }

  void removeAddress(String id) {
    if (_currentUser == null) return;

    final updatedAddresses = List<Address>.from(_currentUser!.savedAddresses)
      ..removeWhere((a) => a.id == id);

    // If we removed the selected address, pick another
    if (_selectedAddress?.id == id) {
      _selectedAddress = updatedAddresses.isNotEmpty
          ? (updatedAddresses.where((a) => a.isDefault).firstOrNull ??
                updatedAddresses.first)
          : null;
    }

    _updateAddresses(updatedAddresses);
  }

  void _updateAddresses(List<Address> newAddresses) {
    _currentUser = User(
      id: _currentUser!.id,
      name: _currentUser!.name,
      email: _currentUser!.email,
      avatarUrl: _currentUser!.avatarUrl,
      savedAddresses: newAddresses,
      savedPaymentMethods: _currentUser!.savedPaymentMethods,
    );
    notifyListeners();
  }

  void addPaymentMethod(PaymentMethod method) {
    if (_currentUser == null) return;

    final updatedMethods = List<PaymentMethod>.from(
      _currentUser!.savedPaymentMethods,
    );

    if (method.isDefault) {
      for (var i = 0; i < updatedMethods.length; i++) {
        if (updatedMethods[i].isDefault) {
          updatedMethods[i] = updatedMethods[i].copyWith(isDefault: false);
        }
      }
    } else if (updatedMethods.isEmpty) {
      method = method.copyWith(isDefault: true);
    }

    updatedMethods.add(method);
    _updatePaymentMethods(updatedMethods);
  }

  void removePaymentMethod(String id) {
    if (_currentUser == null) return;

    final updatedMethods = List<PaymentMethod>.from(
      _currentUser!.savedPaymentMethods,
    )..removeWhere((p) => p.id == id);

    if (_selectedPaymentMethod?.id == id) {
      _selectedPaymentMethod = updatedMethods.isNotEmpty
          ? (updatedMethods.where((p) => p.isDefault).firstOrNull ??
                updatedMethods.first)
          : null;
    }

    _updatePaymentMethods(updatedMethods);
  }

  void _updatePaymentMethods(List<PaymentMethod> newMethods) {
    _currentUser = User(
      id: _currentUser!.id,
      name: _currentUser!.name,
      email: _currentUser!.email,
      avatarUrl: _currentUser!.avatarUrl,
      savedAddresses: _currentUser!.savedAddresses,
      savedPaymentMethods: newMethods,
    );
    notifyListeners();
  }

  Future<void> detectLocation() async {
    _isDetectingLocation = true;
    notifyListeners();

    // Simulate location detection
    await Future.delayed(const Duration(seconds: 2));

    _currentLocation = 'Current Location - 789 New St';
    _isDetectingLocation = false;
    notifyListeners();
  }

  Future<void> signInWithGoogle() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await google.GoogleSignIn.instance.initialize();
      final google.GoogleSignInAccount googleUser;
      try {
        googleUser = await google.GoogleSignIn.instance.authenticate();
      } on google.GoogleSignInException catch (e) {
        if (e.code == google.GoogleSignInExceptionCode.canceled) {
          _isLoading = false;
          notifyListeners();
          return;
        }
        rethrow;
      }

      final google.GoogleSignInAuthentication googleAuth =
          googleUser.authentication;
      final google.GoogleSignInClientAuthorization? authz = await googleUser
          .authorizationClient
          .authorizationForScopes(['email', 'profile']);

      final firebase.OAuthCredential credential =
          firebase.GoogleAuthProvider.credential(
            accessToken: authz?.accessToken,
            idToken: googleAuth.idToken,
          );

      final firebase.UserCredential userCredential = await firebase
          .FirebaseAuth
          .instance
          .signInWithCredential(credential);

      if (userCredential.user != null) {
        // Here we map the Firebase user to our internal User model, or you could update UserRepository.
        _currentUser = User(
          id: userCredential.user!.uid,
          name: userCredential.user!.displayName ?? 'User',
          email: userCredential.user!.email ?? '',
          avatarUrl: userCredential.user!.photoURL ?? '',
          savedAddresses:
              _currentUser?.savedAddresses ??
              [
                Address(
                  id: 'addr-home-1',
                  label: 'Home',
                  recipientName: userCredential.user!.displayName ?? 'User',
                  phone: '+91 9876543210',
                  addressLine1: '12, Example Street',
                  city: 'Coimbatore',
                  state: 'Tamil Nadu',
                  postalCode: '641001',
                  isDefault: true,
                ),
              ],
          savedPaymentMethods: _currentUser?.savedPaymentMethods ?? [],
        );
        _initializeSelectedAddress();
        _initializeSelectedPaymentMethod();
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      await firebase.FirebaseAuth.instance.signOut();
      try {
        await google.GoogleSignIn.instance.signOut();
      } catch (_) {}

      _currentUser = null;
      _selectedAddress = null;
      _selectedPaymentMethod = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
