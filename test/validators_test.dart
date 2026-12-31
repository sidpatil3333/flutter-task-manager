import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/utils/validators.dart';

void main() {
  group('Validators.validateEmail', () {
    test('rejects empty or whitespace email', () {
      expect(Validators.validateEmail(''), isNotNull);
      expect(Validators.validateEmail('   '), isNotNull);
    });

    test('rejects malformed email', () {
      expect(Validators.validateEmail('not-an-email'), isNotNull);
      expect(Validators.validateEmail('user@domain'), isNotNull);
    });

    test('accepts valid email', () {
      expect(Validators.validateEmail('dev@example.com'), isNull);
      expect(Validators.validateEmail('  dev@example.com  '), isNull);
    });
  });

  group('Validators.validatePassword', () {
    test('rejects empty password', () {
      expect(Validators.validatePassword(''), isNotNull);
    });

    test('enforces minimum length on sign up', () {
      expect(Validators.validatePassword('12345', isSignUp: true), isNotNull);
      expect(Validators.validatePassword('123456', isSignUp: true), isNull);
    });

    test('allows any non-empty password on login', () {
      expect(Validators.validatePassword('abc', isSignUp: false), isNull);
    });
  });

  group('Validators.validateConfirmPassword', () {
    test('rejects mismatched password', () {
      expect(
        Validators.validateConfirmPassword('password1', 'password2'),
        isNotNull,
      );
    });

    test('accepts matching password', () {
      expect(
        Validators.validateConfirmPassword('secret123', 'secret123'),
        isNull,
      );
    });
  });

  group('Validators.validateTaskTitle', () {
    test('rejects empty or whitespace title', () {
      expect(Validators.validateTaskTitle(''), isNotNull);
      expect(Validators.validateTaskTitle('   '), isNotNull);
    });

    test('rejects titles longer than 120 characters', () {
      final longTitle = List.filled(121, 'a').join();
      expect(Validators.validateTaskTitle(longTitle), isNotNull);
    });

    test('accepts valid title', () {
      expect(Validators.validateTaskTitle('Prepare demo video'), isNull);
    });
  });

  group('Validators.validateTaskDescription', () {
    test('allows empty description', () {
      expect(Validators.validateTaskDescription(''), isNull);
      expect(Validators.validateTaskDescription(null), isNull);
    });

    test('rejects description longer than 1000 characters', () {
      final longDescription = List.filled(1001, 'x').join();
      expect(Validators.validateTaskDescription(longDescription), isNotNull);
    });
  });
}
