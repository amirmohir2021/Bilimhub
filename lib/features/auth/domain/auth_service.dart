import '../../../data/models/user_model.dart';
import '../../../data/models/user_role.dart';
import 'auth_repository.dart';
import 'auth_validator.dart';

class AuthService {
  final AuthRepository _repository;

  AuthService(this._repository);

  Future<UserModel> signUpWithEmail({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    if (firstName.trim().isEmpty) {
      throw ArgumentError('Ismingizni kiriting');
    }

    if (lastName.trim().isEmpty) {
      throw ArgumentError('Familiyangizni kiriting');
    }

    if (!publicSignupRoles.contains(role)) {
      throw ArgumentError('Ushbu rol orqali ro‘yxatdan o‘tish mumkin emas.');
    }

    final emailError = AuthValidator.validateEmail(email);
    if (emailError != null) throw ArgumentError(emailError);

    final passwordError = AuthValidator.validatePassword(password);
    if (passwordError != null) throw ArgumentError(passwordError);

    return _repository.signUpWithEmail(
      firstName: firstName.trim(),
      lastName: lastName.trim(),
      email: email.trim(),
      password: password,
      role: role,
    );
  }

  Future<void> sendPhoneCode(String phoneNumber) async {
    final error = AuthValidator.validatePhone(phoneNumber);
    if (error != null) throw ArgumentError(error);

    await _repository.sendPhoneCode(_normalizePhone(phoneNumber));
  }

  Future<UserModel> verifyPhoneCode({
    required String phoneNumber,
    required String code,
  }) async {
    final phoneError = AuthValidator.validatePhone(phoneNumber);
    if (phoneError != null) throw ArgumentError(phoneError);

    if (!RegExp(r'^\d{6}$').hasMatch(code.trim())) {
      throw ArgumentError('SMS-kod 6 ta raqamdan iborat bo‘lishi kerak');
    }

    return _repository.verifyPhoneCode(
      phoneNumber: _normalizePhone(phoneNumber),
      code: code.trim(),
    );
  }

  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final error = AuthValidator.validateEmail(email);
    if (error != null) throw ArgumentError(error);

    if (password.isEmpty) {
      throw ArgumentError('Parolni kiriting');
    }

    return _repository.signInWithEmail(email: email.trim(), password: password);
  }

  Future<UserModel> signInWithGoogle() {
    return _repository.signInWithGoogle();
  }

  Future<UserModel?> getCurrentUser() {
    return _repository.getCurrentUser();
  }

  Future<void> signOut() {
    return _repository.signOut();
  }

  String _normalizePhone(String value) {
    final phone = value.trim().replaceAll(RegExp(r'[\s()-]'), '');

    if (phone.startsWith('+')) return phone;
    if (phone.startsWith('998')) return '+$phone';

    return '+998$phone';
  }
}
