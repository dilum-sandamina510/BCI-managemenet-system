/// Centralized reusable validation rules for inputs across the system (DRY).
class ValidationUtils {
  static String? validateRequired(String? value, String fieldName, [int minLength = 0]) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return '$fieldName is required.';
    if (minLength > 0 && trimmed.length < minLength) {
      return '$fieldName must be at least $minLength characters.';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Email address is required.';
    if (!email.contains('@') || !email.contains('.')) {
      return 'Enter a valid email address (e.g. user@bci.edu).';
    }
    return null;
  }

  static String? validatePhone(String? value) {
    final phone = value?.trim() ?? '';
    if (phone.isEmpty) return 'Phone number is required.';
    if (phone.length < 7) return 'Enter a valid phone number.';
    return null;
  }

  static String? validateNumericRange(
    String? value,
    String fieldName,
    int min,
    int max,
  ) {
    final numVal = int.tryParse(value?.trim() ?? '');
    if (numVal == null || numVal < min || numVal > max) {
      return '$fieldName must be a number between $min and $max.';
    }
    return null;
  }
}
