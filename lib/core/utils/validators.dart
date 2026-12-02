/// Reusable form validators for auth and community forms.
abstract class AppValidators {
  AppValidators._();

  static String? email(String? v) {
    final s = v?.trim() ?? '';
    if (s.isEmpty) return 'Email is required';
    final re = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');
    if (!re.hasMatch(s)) return 'Enter a valid email';
    return null;
  }

  static String? password(String? v) {
    final s = v ?? '';
    if (s.isEmpty) return 'Password is required';
    if (s.length < 6) return 'At least 6 characters';
    return null;
  }

  static String? username(String? v) {
    final s = v?.trim() ?? '';
    if (s.isEmpty) return 'Gamer tag is required';
    if (s.length < 3) return 'At least 3 characters';
    final re = RegExp(r'^[a-zA-Z0-9_\.]+$');
    if (!re.hasMatch(s)) return 'Letters, numbers, _ and . only';
    return null;
  }

  static String? required(String? v, {String field = 'This field'}) {
    if ((v ?? '').trim().isEmpty) return '$field is required';
    return null;
  }

  static String? minLength(String? v, int min, {String field = 'This field'}) {
    if ((v ?? '').length < min) return '$field needs at least $min characters';
    return null;
  }
}
