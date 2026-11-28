
import '../../../data/models/user_model.dart';

abstract class AuthRepository {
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
