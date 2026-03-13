import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Migration Verification Tests', () {
    group('Service Files Existence', () {
      test('All required service files should exist in lib/data/services/', () {
        final requiredServiceFiles = [
          'lib/data/services/comic_service.dart',
          'lib/data/services/auth_service.dart',
          'lib/data/services/avatar_service.dart',
          'lib/data/services/follow_service.dart',
          'lib/data/services/notification_service.dart',
          'lib/data/services/comic_cache_service.dart',
        ];

        for (final filePath in requiredServiceFiles) {
          final file = File(filePath);
          expect(
            file.existsSync(),
            isTrue,
            reason: 'Required service file $filePath should exist',
          );
        }
      });
    });

    group('Old Files Should Not Exist', () {
      test('Old api_service.dart file should not exist', () {
        final oldApiServiceFile = File('lib/services/api_service.dart');
        expect(
          oldApiServiceFile.existsSync(),
          isFalse,
          reason: 'Old api_service.dart file should be deleted',
        );
      });

      test('Old test files should not exist in root directory', () {
        final oldTestFiles = [
          'test_api.dart',
          'test_api_simple.dart',
          'test_new_api.dart',
          'test_ngrok_api.dart',
          'test_only_new_api.dart',
          'test_profile_api.dart',
        ];

        for (final filePath in oldTestFiles) {
          final file = File(filePath);
          expect(
            file.existsSync(),
            isFalse,
            reason: 'Old test file $filePath should be deleted',
          );
        }
      });
    });
  });
}
