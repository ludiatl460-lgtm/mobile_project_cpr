import 'package:customer_app/feature/domain/entities/user.dart';
import 'package:customer_app/feature/domain/repositories/user_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum UserStatus { initial, loading, success, failure }

class UserState {
  final UserStatus status;
  final List<User> users;
  final String? message;
  UserState({
    this.status = UserStatus.initial,
    this.users = const [],
    this.message,
  });

  UserState copyWith({UserStatus? status, List<User>? users, String? message}) {
    return UserState(
      status: status ?? this.status,
      users: users ?? this.users,
      message: message,
    );
  }
}

class UserCubit extends Cubit<UserState> {
  final UserRepository repository;
  UserCubit(this.repository) : super(UserState());

  Future<User?> create(User user) async {
    emit(state.copyWith(status: UserStatus.loading));
    try {
      final newUser = await repository.createUser(user);
      emit(
        state.copyWith(
          status: UserStatus.success,
          users: [...state.users, newUser],
        ),
      );
      return newUser;
    } catch (e) {
      emit(state.copyWith(status: UserStatus.failure, message: e.toString()));
      return null;
    }
  }
}
