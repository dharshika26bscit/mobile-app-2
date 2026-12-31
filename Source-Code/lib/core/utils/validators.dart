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

  /// Strips control characters, trims whitespace, and caps length for safe input.
  static String sanitizeText(String value, {int maxLength = 250}) {
    final cleaned = value
        .replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]'), '')
        .trim();
    if (cleaned.length <= maxLength) return cleaned;
    return cleaned.substring(0, maxLength);
  }

  static String? validateGroupName(String? value) {
    final cleaned = sanitizeText(value ?? '', maxLength: 80);
    if (cleaned.isEmpty) return 'Please enter a group name';
    if (cleaned.length < 2) return 'Group name must be at least 2 characters';
    if (cleaned.length > 60) return 'Group name cannot exceed 60 characters';
    return null;
  }

  static String? validateTitle(String? value, {String fieldName = 'Title'}) {
    final cleaned = sanitizeText(value ?? '', maxLength: 120);
    if (cleaned.isEmpty) return 'Please enter a $fieldName';
    if (cleaned.length < 2) return '$fieldName must be at least 2 characters';
    if (cleaned.length > 100) return '$fieldName cannot exceed 100 characters';
    return null;
  }

  static String? validateAmount(
    String? value, {
    double maxAmount = 10000000,
  }) {
    final cleaned = (value ?? '').trim().replaceAll(',', '');
    if (cleaned.isEmpty) return 'Please enter an amount';
    final parsed = double.tryParse(cleaned);
    if (parsed == null || parsed.isNaN || parsed.isInfinite) {
      return 'Enter a valid numeric amount';
    }
    if (parsed <= 0) return 'Amount must be greater than zero';
    if (parsed > maxAmount) return 'Amount exceeds the maximum allowed limit';
    return null;
  }

  static String? validateSafeUrl(String? value) {
    final cleaned = sanitizeText(value ?? '', maxLength: 500);
    if (cleaned.isEmpty) return null;
    final lower = cleaned.toLowerCase();
    if (!lower.startsWith('https://') && !lower.startsWith('http://')) {
      return 'URL must start with https:// or http://';
    }
    final uri = Uri.tryParse(cleaned);
    if (uri == null || !uri.hasAuthority || uri.host.isEmpty) {
      return 'Enter a valid web URL';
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
