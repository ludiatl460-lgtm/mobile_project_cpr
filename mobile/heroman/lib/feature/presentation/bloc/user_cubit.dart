import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:heroman_app/feature/domain/entities/user.dart';
import 'package:heroman_app/feature/domain/repositories/user_repository.dart';

enum UserStatus { loading, success, initial, failure }

class UserState {
  final UserStatus status;
  final User? user;
  final List<User> users;
  final String? message;
  UserState({
    this.status = UserStatus.initial,
    this.user,
    this.message,
    this.users = const [],
  });

  UserState copyWith({
    UserStatus? status,
    User? user,
    List<User>? users,
    String? message,
  }) {
    return UserState(
      user: user ?? this.user,
      status: status ?? this.status,
      message: message ?? this.message,
      users: users ?? this.users,
    );
  }
}

class UserCubit extends Cubit<UserState> {
  final UserRepository repository;
  UserCubit(this.repository) : super(UserState());

  Future<void> update(User user) async {
    emit(state.copyWith(status: UserStatus.loading));
    try {
      await repository.updateUser(user);
      emit(state.copyWith(status: UserStatus.success));
    } catch (e) {
      emit(state.copyWith(message: e.toString(), status: UserStatus.failure));
    }
  }
}
