import 'package:flutter_test/flutter_test.dart';
import 'package:foodx/repositories/user_repository.dart';
import 'package:foodx/controllers/user_controller.dart';

void main() {
  group('UserController', () {
    late UserController controller;
    late UserRepository repo;

    setUp(() {
      repo = UserRepository();
      controller = UserController(repo);
    });

    test('initial state empty', () {
      expect(controller.currentUser, isNull);
      expect(controller.isAuthenticated, isFalse);
      expect(controller.isLoading, isFalse);
    });

    test('load current user empty', () async {
      await controller.loadCurrentUser();
      expect(controller.currentUser, isNull);
      expect(controller.isAuthenticated, isFalse);
      expect(controller.isLoading, isFalse);
    });
  });
}
