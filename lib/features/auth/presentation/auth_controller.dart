import 'package:flutter/foundation.dart';

import '../../../data/models/user_model.dart';
import '../../../data/models/user_role.dart';
import '../domain/auth_service.dart';
import '../domain/auth_status.dart';

class AuthController extends ChangeNotifier {
  final AuthService _authService;

  AuthController(this._authService);

  AuthStatus _status = AuthStatus.initial;
  UserModel? _user;
  String? _errorMessage;
  String? _noticeMessage;

  AuthStatus get status => _status;
  UserModel? get user => _user;
  String? get errorMessage => _errorMessage;
  String? get noticeMessage => _noticeMessage;

  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isLoading => _status == AuthStatus.loading;

  Future<void> checkAuthStatus() async {
    _setLoading();

    try {
      _user = await _authService.getCurrentUser();
      _status = _user == null
          ? AuthStatus.unauthenticated
          : AuthStatus.authenticated;
    } catch (e) {
      _setError(_readableError(e));
    }

    notifyListeners();
  }

  Future<void> signUpWithEmail({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    _setLoading();

    try {
      _user = await _authService.signUpWithEmail(
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
        role: role,
      );

      final currentUser = await _authService.getCurrentUser();

      if (currentUser == null) {
        _user = null;
        _status = AuthStatus.unauthenticated;
        _noticeMessage =
            'Akkaunt yaratildi. Email manzilingizga yuborilgan '
            'tasdiqlash havolasi orqali hisobingizni faollashtiring.';
      } else {
        _user = currentUser;
        _status = AuthStatus.authenticated;
      }
    } catch (e) {
      _setError(_readableError(e));
    }

    notifyListeners();
  }

  Future<void> sendPhoneCode(String phoneNumber) async {
    _setLoading();

    try {
      await _authService.sendPhoneCode(phoneNumber);
      _status = AuthStatus.unauthenticated;
      _noticeMessage = 'SMS-kod telefon raqamingizga yuborildi.';
    } catch (e) {
      _setError(_readableError(e));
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
      _setError(_readableError(e));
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
      _setError(_readableError(e));
    }

    notifyListeners();
  }

  Future<void> signInWithGoogle() async {
    _setLoading();

    try {
      _user = await _authService.signInWithGoogle();
      _status = AuthStatus.authenticated;
    } catch (e) {
      _setError(_readableError(e));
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
      _setError(_readableError(e));
    }

    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void clearNotice() {
    _noticeMessage = null;
    notifyListeners();
  }

  void _setLoading() {
    _status = AuthStatus.loading;
    _errorMessage = null;
    _noticeMessage = null;
    notifyListeners();
  }

  void _setError(String message) {
    _status = AuthStatus.error;
    _errorMessage = message;
  }

  String _readableError(Object error) {
    final message = error.toString();

    if (message.contains('Invalid login credentials')) {
      return 'Email yoki parol noto‘g‘ri.';
    }

    if (message.contains('User already registered')) {
      return 'Bu email orqali akkaunt avval yaratilgan.';
    }

    if (message.contains('Email not confirmed')) {
      return 'Email manzilingiz hali tasdiqlanmagan.';
    }

    if (message.startsWith('Bad state:')) {
      return message.replaceFirst('Bad state:', '').trim();
    }

    if (error is ArgumentError) {
      return error.message.toString();
    }

    return message.replaceFirst('Exception:', '').trim();
  }
}
