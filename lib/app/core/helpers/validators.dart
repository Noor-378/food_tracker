abstract final class Validators {
  static const String requiredKey = 'validation_required';
  static const String invalidNumberKey = 'validation_invalid_number';
  static const String nonNegativeKey = 'validation_non_negative';
  static const String positiveKey = 'validation_positive';
  static const String tooLargeKey = 'validation_too_large';
  static const String tooLongKey = 'validation_too_long';

  static double? parseNumber(String? input) {
    if (input == null) return null;
    final normalized = _normalizeDigits(input.trim()).replaceAll(',', '.');
    if (normalized.isEmpty) return null;
    final value = double.tryParse(normalized);
    if (value == null || value.isNaN || value.isInfinite) return null;
    return value;
  }

  static String? requiredText(String? input, {int maxLength = 200}) {
    final trimmed = input?.trim() ?? '';
    if (trimmed.isEmpty) return requiredKey;
    if (trimmed.length > maxLength) return tooLongKey;
    return null;
  }

  static String? optionalText(String? input, {int maxLength = 1000}) {
    if ((input?.trim().length ?? 0) > maxLength) return tooLongKey;
    return null;
  }

  static String? optionalNonNegative(String? input, {double max = 100000}) {
    if (input == null || input.trim().isEmpty) return null;
    return _checkNumber(input, allowZero: true, max: max);
  }

  static String? optionalPositive(String? input, {double max = 100000}) {
    if (input == null || input.trim().isEmpty) return null;
    return _checkNumber(input, allowZero: false, max: max);
  }

  static String? requiredPositive(String? input, {double max = 100000}) {
    if (input == null || input.trim().isEmpty) return requiredKey;
    return _checkNumber(input, allowZero: false, max: max);
  }

  static String? _checkNumber(String input, {required bool allowZero, required double max}) {
    final value = parseNumber(input);
    if (value == null) return invalidNumberKey;
    if (value < 0) return nonNegativeKey;
    if (!allowZero && value == 0) return positiveKey;
    if (value > max) return tooLargeKey;
    return null;
  }

  static String _normalizeDigits(String input) {
    const arabicIndic = '٠١٢٣٤٥٦٧٨٩';
    const easternArabicIndic = '۰۱۲۳۴۵۶۷۸۹';
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      final char = String.fromCharCode(rune);
      final arabicIndex = arabicIndic.indexOf(char);
      final easternIndex = easternArabicIndic.indexOf(char);
      if (arabicIndex >= 0) {
        buffer.write(arabicIndex);
      } else if (easternIndex >= 0) {
        buffer.write(easternIndex);
      } else if (char == '٫') {
        buffer.write('.');
      } else {
        buffer.write(char);
      }
    }
    return buffer.toString();
  }
}
