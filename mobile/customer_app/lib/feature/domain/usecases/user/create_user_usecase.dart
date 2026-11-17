import 'package:customer_app/feature/domain/entities/user.dart';
import 'package:customer_app/feature/domain/repositories/user_repository.dart';

class CreateUserUsecase {
  final UserRepository repository;
  CreateUserUsecase(this.repository);
  Future<User> call(User user) {
    return repository.createUser(user);
  }
}
