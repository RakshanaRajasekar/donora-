abstract final class DonoraValidators {
  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$',
  );

  static String? requiredField(String? value, {String label = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    return null;
  }

  static String? positiveAmount(String? value, {String label = 'Amount'}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return '$label is required';
    final normalized = trimmed.replaceAll(',', '');
    final parsed = double.tryParse(normalized);
    if (parsed == null) return 'Enter a valid number';
    if (parsed <= 0) return '$label must be greater than zero';
    if (parsed > 100000000) return '$label is too large';
    return null;
  }

  static String? email(String? value, {bool required = false}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return required ? 'Email is required' : null;
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? phone(String? value, {bool required = false}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return required ? 'Phone number is required' : null;
    }
    final digits = normalizePhone(trimmed);
    if (digits.length < 7 || digits.length > 15) {
      return 'Enter a valid phone number (7-15 digits)';
    }
    return null;
  }

  static String normalizeEmail(String value) => value.trim().toLowerCase();

  static String normalizePhone(String value) =>
      value.replaceAll(RegExp(r'\D'), '');

  static int passwordStrengthScore(String password) {
    if (password.isEmpty) return 0;
    var score = 0;
    if (password.length >= 8) score++;
    if (RegExp(r'[A-Z]').hasMatch(password)) score++;
    if (RegExp(r'[a-z]').hasMatch(password)) score++;
    if (RegExp(r'\d').hasMatch(password)) score++;
    if (RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=\[\]\\\/~`]').hasMatch(password)) {
      score++;
    }
    return score;
  }

  static String? strongPassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return 'Password is required';
    if (password.length < 8) return 'Use at least 8 characters';
    if (!RegExp(r'[A-Z]').hasMatch(password)) {
      return 'Include at least one uppercase letter';
    }
    if (!RegExp(r'[a-z]').hasMatch(password)) {
      return 'Include at least one lowercase letter';
    }
    if (!RegExp(r'\d').hasMatch(password)) {
      return 'Include at least one number';
    }
    if (!RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=\[\]\\\/~`]').hasMatch(password)) {
      return 'Include at least one special character';
    }
    return null;
  }

  static String? otpCode(String? value) {
    final digits = (value ?? '').trim();
    if (digits.length != 6 || int.tryParse(digits) == null) {
      return 'Enter the 6-digit verification code';
    }
    return null;
  }

  static String sanitizeText(String value) {
    return value
        .replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static bool containsSpamContent(String value) {
    final text = value.trim();
    if (text.isEmpty) return false;
    // Detect 6+ repeated identical characters (e.g. "aaaaaaa" or "!!!!!!").
    if (RegExp(r'(.)\1{5,}').hasMatch(text)) return true;
    // Detect excessive URLs in a single submission.
    final urlMatches = RegExp(r'https?://', caseSensitive: false).allMatches(text);
    if (urlMatches.length >= 3) return true;
    return false;
  }

  static String? safeText(
    String? value, {
    String label = 'Text',
    int minLength = 3,
    int maxLength = 500,
  }) {
    final cleaned = sanitizeText(value ?? '');
    if (cleaned.isEmpty) return '$label is required';
    if (cleaned.length < minLength) {
      return '$label must be at least $minLength characters';
    }
    if (cleaned.length > maxLength) {
      return '$label must be under $maxLength characters';
    }
    if (containsSpamContent(cleaned)) {
      return '$label looks like spam or repetitive text';
    }
    return null;
  }

  static double? parseAmount(String? value) {
    if (value == null) return null;
    return double.tryParse(value.trim().replaceAll(',', ''));
  }
}
