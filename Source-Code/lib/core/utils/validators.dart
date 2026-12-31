/// Reusable form validators for authentication and user inputs.
abstract final class Validators {
  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _letterRegex = RegExp(r'[A-Za-z]');
  static final RegExp _digitRegex = RegExp(r'\d');

  static String? validateName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Please enter your full name';
    if (trimmed.length < 2) return 'Name must be at least 2 characters';
    return null;
  }

  static String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Please enter your email address';
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'Please enter a password';
    if (text.length < 8) return 'Password must be at least 8 characters';
    if (!_letterRegex.hasMatch(text) || !_digitRegex.hasMatch(text)) {
      return 'Include at least one letter and one number';
    }
    return null;
  }

  static String? validateLoginPassword(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'Please enter your password';
    if (text.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  static String? validateConfirmPassword(String? value, String password) {
    final text = value ?? '';
    if (text.isEmpty) return 'Please confirm your password';
    if (text != password) return 'Passwords do not match';
    return null;
  }

  static String? validatePhone(String? value, {bool required = false}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return required ? 'Please enter your phone number' : null;
    }
    final digitsOnly = trimmed.replaceAll(RegExp(r'[^\d]'), '');
    if (digitsOnly.length < 7 || digitsOnly.length > 15) {
      return 'Enter a valid phone number (7–15 digits)';
    }
    if (!RegExp(r'^\+?[\d\s\-()]+$').hasMatch(trimmed)) {
      return 'Phone number contains invalid characters';
    }
    return null;
  }

  /// Returns a password strength score from 0 (empty) to 3 (strong).
  static int passwordStrength(String value) {
    if (value.isEmpty) return 0;
    var score = 0;
    if (value.length >= 8) score++;
    if (_letterRegex.hasMatch(value) && _digitRegex.hasMatch(value)) score++;
    if (value.length >= 10 || RegExp(r'[^A-Za-z0-9]').hasMatch(value)) score++;
    return score;
  }
}
