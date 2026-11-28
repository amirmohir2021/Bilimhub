
import 'package:flutter/foundation.dart';

import '../../../data/models/user_model.dart';
import '../domain/auth_service.dart';
import '../domain/auth_status.dart';

class AuthController extends ChangeNotifier {
  final AuthService _authService;

  AuthController(this._authService);

  AuthStatus _status = AuthStatus.initial;
  UserModel? _user;
  String? _errorMessage;

  AuthStatus get status => _status;
  UserModel? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  Future<void> checkAuthStatus() async {
    _setLoading();

    try {
      _user = await _authService.getCurrentUser();
      _status = _user == null
          ? AuthStatus.unauthenticated
          : AuthStatus.authenticated;
    } catch (e) {
      _setError('Foydalanuvchi holatini tekshirishda xatolik yuz berdi');
    }

    notifyListeners();
  }

  Future<void> sendPhoneCode(String phoneNumber) async {
    _setLoading();

    try {
      await _authService.sendPhoneCode(phoneNumber);
      _status = AuthStatus.unauthenticated;
    } catch (e) {
      _setError(e.toString());
    }

    notifyListeners();
  }

  Future<void> verifyPhoneCode({
    required String phoneNumber,
    required String code,
  }) async {
    _setLoading();

    try {
      _user = await _authService.verifyPhoneCode(
        phoneNumber: phoneNumber,
        code: code,
      );
      _status = AuthStatus.authenticated;
    } catch (e) {
      _setError(e.toString());
    }

    notifyListeners();
  }

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    _setLoading();

    try {
      _user = await _authService.signInWithEmail(
        email: email,
        password: password,
      );
      _status = AuthStatus.authenticated;
    } catch (e) {
      _setError(e.toString());
    }

    notifyListeners();
  }

  Future<void> signInWithGoogle() async {
    _setLoading();

    try {
      _user = await _authService.signInWithGoogle();
      _status = AuthStatus.authenticated;
    } catch (e) {
      _setError(e.toString());
    }

    notifyListeners();
  }

  Future<void> signOut() async {
    _setLoading();

    try {
      await _authService.signOut();
      _user = null;
      _status = AuthStatus.unauthenticated;
    } catch (e) {
      _setError('Hisobdan chiqishda xatolik yuz berdi');
    }

    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading() {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();
  }

  void _setError(String message) {
    _status = AuthStatus.error;
    _errorMessage = message;
  }
}
