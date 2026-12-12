import 'package:flutter_test/flutter_test.dart';
import 'package:food_tracker/app/core/helpers/validators.dart';

void main() {
  group('parseNumber', () {
    test('parses plain and decimal values', () {
      expect(Validators.parseNumber('12'), 12);
      expect(Validators.parseNumber(' 12.5 '), 12.5);
      expect(Validators.parseNumber('12,5'), 12.5);
    });

    test('parses Arabic-Indic and Persian digits', () {
      expect(Validators.parseNumber('١٢٣'), 123);
      expect(Validators.parseNumber('٢٫٥'), 2.5);
      expect(Validators.parseNumber('۴۵'), 45);
    });

    test('returns null for empty or invalid input', () {
      expect(Validators.parseNumber(null), isNull);
      expect(Validators.parseNumber(''), isNull);
      expect(Validators.parseNumber('   '), isNull);
      expect(Validators.parseNumber('abc'), isNull);
      expect(Validators.parseNumber('NaN'), isNull);
      expect(Validators.parseNumber('Infinity'), isNull);
    });
  });

  group('requiredText', () {
    test('rejects empty and whitespace only text', () {
      expect(Validators.requiredText(null), Validators.requiredKey);
      expect(Validators.requiredText(''), Validators.requiredKey);
      expect(Validators.requiredText('   '), Validators.requiredKey);
    });

    test('accepts text and enforces maximum length', () {
      expect(Validators.requiredText('Apple'), isNull);
      expect(Validators.requiredText('تفاحة'), isNull);
      expect(Validators.requiredText('a' * 201), Validators.tooLongKey);
    });
  });

  group('optionalText', () {
    test('allows empty and rejects overly long text', () {
      expect(Validators.optionalText(null), isNull);
      expect(Validators.optionalText(''), isNull);
      expect(Validators.optionalText('a' * 1001), Validators.tooLongKey);
    });
  });

  group('optionalNonNegative', () {
    test('empty input is valid because the field is optional', () {
      expect(Validators.optionalNonNegative(null), isNull);
      expect(Validators.optionalNonNegative(''), isNull);
    });

    test('zero is a valid known value', () {
      expect(Validators.optionalNonNegative('0'), isNull);
    });

    test('rejects invalid, negative and too large values', () {
      expect(Validators.optionalNonNegative('x'), Validators.invalidNumberKey);
      expect(Validators.optionalNonNegative('-1'), Validators.nonNegativeKey);
      expect(Validators.optionalNonNegative('100001'), Validators.tooLargeKey);
      expect(Validators.optionalNonNegative('50', max: 10), Validators.tooLargeKey);
    });
  });

  group('optionalPositive', () {
    test('rejects zero but allows empty', () {
      expect(Validators.optionalPositive(''), isNull);
      expect(Validators.optionalPositive('0'), Validators.positiveKey);
      expect(Validators.optionalPositive('0.5'), isNull);
    });
  });

  group('requiredPositive', () {
    test('requires a value greater than zero', () {
      expect(Validators.requiredPositive(''), Validators.requiredKey);
      expect(Validators.requiredPositive('0'), Validators.positiveKey);
      expect(Validators.requiredPositive('-3'), Validators.nonNegativeKey);
      expect(Validators.requiredPositive('250'), isNull);
    });
  });
}
