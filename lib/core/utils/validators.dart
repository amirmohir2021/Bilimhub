
class AppValidators {
  AppValidators._();

  static String? requiredField(
      String? value, {
        String fieldName = 'Bu maydon',
      }) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName kiritilishi shart';
    }

    return null;
  }

  static String? name(String? value) {
    final requiredError = requiredField(
      value,
      fieldName: 'Ism',
    );

    if (requiredError != null) return requiredError;

    if (value!.trim().length < 2) {
      return 'Ism kamida 2 ta belgidan iborat bo‘lishi kerak';
    }

    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    final pattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    if (!pattern.hasMatch(value.trim())) {
      return 'Elektron pochta manzili noto‘g‘ri';
    }

    return null;
  }

  static String? phoneNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Telefon raqami kiritilishi shart';
    }

    final digits = value.replaceAll(RegExp(r'\D'), '');

    if (digits.length < 9 || digits.length > 15) {
      return 'Telefon raqami noto‘g‘ri';
    }

    return null;
  }
}
