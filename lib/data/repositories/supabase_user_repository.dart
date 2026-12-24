import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/user_model.dart';
import '../models/user_role.dart';
import 'user_repository.dart';

class SupabaseUserRepository implements UserRepository {
  final SupabaseClient _client;

  SupabaseUserRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  @override
  Future<UserModel?> getUserById(String id) async {
    final profile = await _client
        .from('profiles')
        .select()
        .eq('id', id)
        .maybeSingle();

    if (profile == null) return null;

    final roleRows = await _client
        .from('user_roles')
        .select('role')
        .eq('user_id', id);

    final roles = roleRows
        .map((row) => _roleFromDatabase(row['role'] as String))
        .toList();

    final authUser = _client.auth.currentUser;
    final isCurrentUser = authUser?.id == id;

    return UserModel(
      id: profile['id'] as String,
      firstName: profile['first_name'] as String? ?? '',
      lastName: profile['last_name'] as String? ?? '',
      phoneNumber: isCurrentUser ? authUser?.phone : null,
      email: isCurrentUser ? authUser?.email : null,
      birthDate: profile['birth_date'] == null
          ? null
          : DateTime.parse(profile['birth_date'] as String),
      roles: roles,
      createdAt: DateTime.parse(profile['created_at'] as String),
      isActive: true,
    );
  }

  @override
  Future<void> saveUser(UserModel user) async {
    await _client.from('profiles').upsert({
      'id': user.id,
      'first_name': user.firstName,
      'last_name': user.lastName,
      'birth_date': user.birthDate?.toIso8601String().split('T').first,
      'created_at': user.createdAt.toIso8601String(),
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  @override
  Future<void> updateUser(UserModel user) async {
    await _client
        .from('profiles')
        .update({
          'first_name': user.firstName,
          'last_name': user.lastName,
          'birth_date': user.birthDate?.toIso8601String().split('T').first,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', user.id);
  }

  @override
  Future<void> deleteUser(String id) async {
    throw UnsupportedError(
      'Hisobni o‘chirish faqat xavfsiz server funksiyasi orqali bajariladi.',
    );
  }

  UserRole _roleFromDatabase(String role) {
    switch (role) {
      case 'student':
        return UserRole.student;
      case 'parent':
        return UserRole.parent;
      case 'teacher':
        return UserRole.teacher;
      case 'mentor':
        return UserRole.mentor;
      case 'center_representative':
        return UserRole.centerRepresentative;
      case 'administrator':
        return UserRole.administrator;
      default:
        throw FormatException('Noma’lum foydalanuvchi roli: $role');
    }
  }
}
