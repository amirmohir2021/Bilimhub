
import '../../data/models/user_model.dart';
import '../../data/repositories/user_repository.dart';
import 'app_service.dart';

class UserService implements AppService {
  final UserRepository repository;

  UserService({
    required this.repository,
  });

  @override
  Future<void> initialize() async {
    // Hozircha maxsus boshlang‘ich amal talab qilinmaydi.
  }

  Future<UserModel?> getUser(String id) {
    return repository.getUserById(id);
  }

  Future<void> createUser(UserModel user) {
    return repository.saveUser(user);
  }

  Future<void> updateUser(UserModel user) {
    return repository.updateUser(user);
  }

  Future<void> deleteUser(String id) {
    return repository.deleteUser(id);
  }
}
