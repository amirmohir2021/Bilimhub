class AuthValidator {
  static String? validatePhone(String value) {
    final phone = value.trim().replaceAll(RegExp(r'[\s()-]'), '');

    if (phone.isEmpty) {
      return 'Telefon raqamini kiriting';
    }

    final normalized = phone.startsWith('+')
        ? phone
        : phone.startsWith('998')
        ? '+$phone'
        : '+998$phone';

    if (!RegExp(r'^\+998\d{9}$').hasMatch(normalized)) {
      return 'Telefon raqami noto‘g‘ri';
    }

    return null;
  }

  static String? validateEmail(String value) {
    final email = value.trim();

    if (email.isEmpty) {
      return 'Email manzilini kiriting';
    }

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Email manzili noto‘g‘ri';
    }

    return null;
  }

  static String? validatePassword(String value) {
    if (value.isEmpty) {
      return 'Parolni kiriting';
    }

    if (value.length < 8) {
      return 'Parol kamida 8 ta belgidan iborat bo‘lishi kerak';
    }

    return null;
  }
}
