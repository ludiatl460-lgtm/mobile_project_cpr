import 'package:customer_app/feature/data/datasources/user_remote_datasource.dart';
import 'package:customer_app/feature/data/models/user_model.dart';
import 'package:customer_app/feature/domain/entities/user.dart';
import 'package:customer_app/feature/domain/repositories/user_repository.dart';

class UserRepositoryImpl implements UserRepository {
  final UserRemoteDatasource remote;
  UserRepositoryImpl(this.remote);

  @override
  Future<User> createUser(User user) {
    final model = UserModel.formEntity(user);
    return remote.createUser(model);
  }
}
