
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bilimhub/data/models/user_model.dart';
import 'package:bilimhub/data/models/user_role.dart';
import 'package:bilimhub/data/repositories/local_user_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late LocalUserRepository repository;

  final testUser = UserModel(
    id: 'test-user-001',
    firstName: 'Ali',
    lastName: 'Valiyev',
    phoneNumber: '+998901234567',
    email: 'ali@example.com',
    roles: [UserRole.student, UserRole.parent],
    createdAt: DateTime(2026, 11, 29),
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    repository = LocalUserRepository();
  });

  test('Foydalanuvchini saqlash va qayta o‘qish', () async {
    await repository.saveUser(testUser);

    final result = await repository.getUserById(testUser.id);

    expect(result, isNotNull);
    expect(result!.firstName, 'Ali');
    expect(result.lastName, 'Valiyev');
    expect(result.phoneNumber, '+998901234567');
    expect(result.roles, [UserRole.student, UserRole.parent]);
  });

  test('Foydalanuvchi ma’lumotlarini yangilash', () async {
    await repository.saveUser(testUser);

    final updatedUser = testUser.copyWith(
      firstName: 'Hasan',
    );

    await repository.updateUser(updatedUser);

    final result = await repository.getUserById(testUser.id);

    expect(result!.firstName, 'Hasan');
  });

  test('Foydalanuvchini o‘chirish', () async {
    await repository.saveUser(testUser);

    await repository.deleteUser(testUser.id);

    final result = await repository.getUserById(testUser.id);

    expect(result, isNull);
  });
}
