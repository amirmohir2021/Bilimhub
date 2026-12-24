import 'package:flutter_test/flutter_test.dart';
import 'package:lumio/data/models/user_model.dart';
import 'package:lumio/data/models/user_role.dart';
import 'package:lumio/features/auth/domain/auth_repository.dart';
import 'package:lumio/features/auth/domain/auth_service.dart';
import 'package:lumio/features/auth/domain/auth_status.dart';
import 'package:lumio/features/auth/presentation/auth_controller.dart';

class FakeAuthRepository implements AuthRepository {
  UserModel? currentUser;
  String? sentPhoneNumber;
  String? registeredEmail;
  UserRole? registeredRole;
  bool shouldFail = false;

  final UserModel testUser = UserModel(
    id: 'test-001',
    firstName: 'Ali',
    lastName: 'Valiyev',
    phoneNumber: '+998901234567',
    roles: [UserRole.student],
    createdAt: DateTime(2026, 11, 29),
  );

  void _checkError() {
    if (shouldFail) {
      throw Exception('Test xatoligi');
    }
  }

  @override
  Future<UserModel> signUpWithEmail({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    _checkError();

    registeredEmail = email;
    registeredRole = role;

    currentUser = UserModel(
      id: testUser.id,
      firstName: firstName,
      lastName: lastName,
      email: email,
      roles: [role],
      createdAt: testUser.createdAt,
    );

    return currentUser!;
  }

  @override
  Future<void> sendPhoneCode(String phoneNumber) async {
    _checkError();
    sentPhoneNumber = phoneNumber;
  }

  @override
  Future<UserModel> verifyPhoneCode({
    required String phoneNumber,
    required String code,
  }) async {
    _checkError();
    currentUser = testUser;
    return testUser;
  }

  @override
  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  }) async {
    _checkError();
    currentUser = testUser;
    return testUser;
  }

  @override
  Future<UserModel> signInWithGoogle() async {
    _checkError();
    currentUser = testUser;
    return testUser;
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    _checkError();
    return currentUser;
  }

  @override
  Future<void> signOut() async {
    _checkError();
    currentUser = null;
  }
}

void main() {
  late FakeAuthRepository repository;
  late AuthController controller;

  setUp(() {
    repository = FakeAuthRepository();
    controller = AuthController(AuthService(repository));
  });

  tearDown(() {
    controller.dispose();
  });

  test('Boshlangich holat unauthenticated emas', () {
    expect(controller.status, AuthStatus.initial);
    expect(controller.user, isNull);
    expect(controller.isAuthenticated, false);
  });

  test('Foydalanuvchi holatini tekshirish', () async {
    await controller.checkAuthStatus();

    expect(controller.status, AuthStatus.unauthenticated);
  });

  test('Email orqali ro‘yxatdan o‘tish va rolni uzatish', () async {
    await controller.signUpWithEmail(
      firstName: 'Ali',
      lastName: 'Valiyev',
      email: 'ali@example.com',
      password: 'test12345',
      role: UserRole.teacher,
    );

    expect(repository.registeredEmail, 'ali@example.com');
    expect(repository.registeredRole, UserRole.teacher);
    expect(controller.status, AuthStatus.authenticated);
    expect(controller.user?.firstName, 'Ali');
    expect(controller.user?.lastName, 'Valiyev');
    expect(controller.user?.hasRole(UserRole.teacher), true);
  });

  test('Administrator ommaviy ro‘yxatdan o‘ta olmaydi', () async {
    await controller.signUpWithEmail(
      firstName: 'Ali',
      lastName: 'Valiyev',
      email: 'admin@example.com',
      password: 'test12345',
      role: UserRole.administrator,
    );

    expect(controller.status, AuthStatus.error);
    expect(repository.registeredEmail, isNull);
    expect(controller.errorMessage, contains('rol'));
  });

  test('Telefon raqamiga SMS kod yuborish', () async {
    await controller.sendPhoneCode('901234567');

    expect(repository.sentPhoneNumber, '+998901234567');
    expect(controller.status, AuthStatus.unauthenticated);
    expect(controller.noticeMessage, isNotNull);
  });

  test('SMS kodni tasdiqlash va tizimga kirish', () async {
    await controller.verifyPhoneCode(phoneNumber: '901234567', code: '123456');

    expect(controller.status, AuthStatus.authenticated);
    expect(controller.user?.id, 'test-001');
    expect(controller.isAuthenticated, true);
  });

  test('Email orqali tizimga kirish', () async {
    await controller.signInWithEmail(
      email: 'ali@example.com',
      password: 'test12345',
    );

    expect(controller.status, AuthStatus.authenticated);
    expect(controller.user?.id, 'test-001');
  });

  test('Google orqali tizimga kirish', () async {
    await controller.signInWithGoogle();

    expect(controller.status, AuthStatus.authenticated);
    expect(controller.user?.firstName, 'Ali');
  });

  test('Tizimdan chiqish', () async {
    await controller.verifyPhoneCode(phoneNumber: '901234567', code: '123456');

    await controller.signOut();

    expect(controller.status, AuthStatus.unauthenticated);
    expect(controller.user, isNull);
  });

  test('Xatolik holatini boshqarish', () async {
    repository.shouldFail = true;

    await controller.signInWithGoogle();

    expect(controller.status, AuthStatus.error);
    expect(controller.errorMessage, isNotNull);
  });

  test('Xatolik xabarini tozalash', () async {
    repository.shouldFail = true;

    await controller.signInWithGoogle();
    controller.clearError();

    expect(controller.errorMessage, isNull);
  });
}
