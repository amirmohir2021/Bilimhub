import '../../../data/models/user_model.dart';
import '../../../data/models/user_role.dart';

abstract class AuthRepository {
  Future<UserModel> signUpWithEmail({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required UserRole role,
  });

  Future<void> sendPhoneCode(String phoneNumber);

  Future<UserModel> verifyPhoneCode({
    required String phoneNumber,
    required String code,
  });

  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  });

  Future<UserModel> signInWithGoogle();

  Future<UserModel?> getCurrentUser();

  Future<void> signOut();
}
