import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../data/models/user_model.dart';
import '../../../data/models/user_role.dart';
import '../../../data/repositories/supabase_user_repository.dart';
import '../domain/auth_repository.dart';

class SupabaseAuthRepository implements AuthRepository {
  final SupabaseClient _client;
  late final SupabaseUserRepository _userRepository;

  SupabaseAuthRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client {
    _userRepository = SupabaseUserRepository(client: _client);
  }

  @override
  Future<UserModel> signUpWithEmail({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    if (!publicSignupRoles.contains(role)) {
      throw ArgumentError('Administrator rolini tanlab bo‘lmaydi.');
    }

    final response = await _client.auth.signUp(
      email: email.trim(),
      password: password,
      data: {
        'first_name': firstName.trim(),
        'last_name': lastName.trim(),
        'requested_role': role.databaseValue,
      },
    );

    final user = response.user;
    if (user == null) {
      throw const AuthException('Ro‘yxatdan o‘tish amalga oshmadi.');
    }

    return _buildUser(user);
  }

  @override
  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final response = await _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );

    final user = response.user;
    if (user == null) {
      throw const AuthException('Tizimga kirish amalga oshmadi.');
    }

    return _buildUser(user);
  }

  @override
  Future<void> sendPhoneCode(String phoneNumber) async {
    await _client.auth.signInWithOtp(phone: phoneNumber);
  }

  @override
  Future<UserModel> verifyPhoneCode({
    required String phoneNumber,
    required String code,
  }) async {
    final response = await _client.auth.verifyOTP(
      phone: phoneNumber,
      token: code,
      type: OtpType.sms,
    );

    final user = response.user;
    if (user == null) {
      throw const AuthException('SMS-kod tasdiqlanmadi.');
    }

    return _buildUser(user);
  }

  @override
  Future<UserModel> signInWithGoogle() async {
    throw UnsupportedError(
      'Google orqali kirish OAuth redirect sozlangandan keyin yoqiladi.',
    );
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;

    return _buildUser(user);
  }

  @override
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  Future<UserModel> _buildUser(User user) async {
    final profile = await _userRepository.getUserById(user.id);

    if (profile != null) {
      return profile.copyWith(email: user.email, phoneNumber: user.phone);
    }

    final metadata = user.userMetadata ?? {};

    return UserModel(
      id: user.id,
      firstName: metadata['first_name'] as String? ?? '',
      lastName: metadata['last_name'] as String? ?? '',
      email: user.email,
      phoneNumber: user.phone,
      roles: const [],
      createdAt: DateTime.tryParse(user.createdAt) ?? DateTime.now(),
    );
  }
}
