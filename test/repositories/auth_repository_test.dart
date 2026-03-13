import 'package:flutter_test/flutter_test.dart';
import 'package:demo/data/repositories/auth_repository.dart';

/// Unit tests for AuthRepository
/// Run: flutter test test/repositories/auth_repository_test.dart
void main() {
  group('AuthRepository', () {
    late AuthRepository authRepository;

    setUp(() {
      authRepository = AuthRepository();
    });

    test('should create instance', () {
      expect(authRepository, isNotNull);
    });

    test('isLoggedIn should return bool', () async {
      final isLoggedIn = await authRepository.isLoggedIn();
      
      expect(isLoggedIn, isA<bool>());
    });

    test('getCurrentUserData should return Map or null', () async {
      final userData = await authRepository.getCurrentUserData();
      
      expect(userData == null || userData is Map<String, dynamic>, true);
    });
  });
}

