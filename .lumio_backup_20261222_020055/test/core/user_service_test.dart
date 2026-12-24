
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bilimhub/core/services/user_service.dart';
import 'package:bilimhub/data/models/user_model.dart';
import 'package:bilimhub/data/models/user_role.dart';
import 'package:bilimhub/data/repositories/local_user_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late UserService userService;

  final user = UserModel(
    id: 'service-test-001',
    firstName: 'Zafar',
    lastName: 'Karimov',
    roles: [UserRole.student],
    createdAt: DateTime(2026, 11, 29),
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});

    userService = UserService(
      repository: LocalUserRepository(),
    );
  });

  test('UserService boshlang‘ich holatda ishga tushadi', () async {
    await expectLater(userService.initialize(), completes);
  });

  test('UserService foydalanuvchini yaratadi va topadi', () async {
    await userService.createUser(user);

    final result = await userService.getUser(user.id);

    expect(result, isNotNull);
    expect(result!.fullName, 'Zafar Karimov');
  });

  test('UserService foydalanuvchini yangilaydi', () async {
    await userService.createUser(user);

    final updatedUser = user.copyWith(
      firstName: 'Jasur',
    );

    await userService.updateUser(updatedUser);

    final result = await userService.getUser(user.id);

    expect(result!.firstName, 'Jasur');
  });

  test('UserService foydalanuvchini o‘chiradi', () async {
    await userService.createUser(user);

    await userService.deleteUser(user.id);

    final result = await userService.getUser(user.id);

    expect(result, isNull);
  });
}
