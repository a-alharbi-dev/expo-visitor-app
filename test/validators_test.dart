import 'package:flutter_test/flutter_test.dart';
import 'package:expo_app/utils/validators.dart';

void main() {
  group('Email validator', () {
    test('accepts a valid email', () {
      expect(Validators.email('abrar@gmail.com'), isNull);
    });
    test('rejects empty email', () {
      expect(Validators.email(''), 'Email is required');
    });
    test('rejects email without @', () {
      expect(Validators.email('abrargmail.com'), 'Enter a valid email address');
    });
    test('rejects email without domain', () {
      expect(Validators.email('abrar@'), 'Enter a valid email address');
    });
  });

  group('Password validator', () {
    test('accepts 8 characters', () {
      expect(Validators.password('abc12345'), isNull);
    });
    test('rejects empty password', () {
      expect(Validators.password(''), 'Password is required');
    });
    test('rejects short password', () {
      expect(Validators.password('abc123'),
          'Password must be at least 8 characters');
    });
  });

  group('Name validator', () {
    test('accepts a name', () {
      expect(Validators.name('Abrar'), isNull);
    });
    test('rejects empty name', () {
      expect(Validators.name('   '), 'Full name is required');
    });
  });
}
