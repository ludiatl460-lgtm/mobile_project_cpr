import 'package:customer_app/feature/domain/entities/user.dart';

abstract class UserRepository {
  Future<User> createUser(User user);
}
