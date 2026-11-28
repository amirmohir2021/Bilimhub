
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';
import 'user_repository.dart';

class LocalUserRepository implements UserRepository {
  static const String _keyPrefix = 'bilimhub_user_';

  @override
  Future<UserModel?> getUserById(String id) async {
    final preferences = await SharedPreferences.getInstance();
    final jsonString = preferences.getString('$_keyPrefix$id');

    if (jsonString == null) return null;

    try {
      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      return UserModel.fromJson(json);
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  @override
  Future<void> saveUser(UserModel user) async {
    final preferences = await SharedPreferences.getInstance();

    final jsonString = jsonEncode(user.toJson());

    await preferences.setString(
      '$_keyPrefix${user.id}',
      jsonString,
    );
  }

  @override
  Future<void> updateUser(UserModel user) async {
    await saveUser(user);
  }

  @override
  Future<void> deleteUser(String id) async {
    final preferences = await SharedPreferences.getInstance();

    await preferences.remove('$_keyPrefix$id');
  }
}
