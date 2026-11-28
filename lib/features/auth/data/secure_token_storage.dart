
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureTokenStorage {
  static const String _accessTokenKey = 'bilimhub_access_token';
  static const String _refreshTokenKey = 'bilimhub_refresh_token';

  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    if (accessToken.trim().isEmpty) {
      throw ArgumentError('Access token bo‘sh bo‘lishi mumkin emas');
    }

    await _storage.write(
      key: _accessTokenKey,
      value: accessToken,
    );

    if (refreshToken != null && refreshToken.trim().isNotEmpty) {
      await _storage.write(
        key: _refreshTokenKey,
        value: refreshToken,
      );
    } else {
      await _storage.delete(key: _refreshTokenKey);
    }
  }

  Future<String?> getAccessToken() {
    return _storage.read(key: _accessTokenKey);
  }

  Future<String?> getRefreshToken() {
    return _storage.read(key: _refreshTokenKey);
  }

  Future<bool> hasAccessToken() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> clearTokens() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _refreshTokenKey);
  }
}
