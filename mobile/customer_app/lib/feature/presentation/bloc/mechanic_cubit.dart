import 'package:customer_app/feature/domain/entities/mechanic.dart';
import 'package:customer_app/feature/domain/repositories/mechanic_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum MechanicStatus { initial, loading, success, failure }

class MechanicState {
  final MechanicStatus status;
  final List<Mechanic> mechanics;
  final String? message;

  MechanicState({
    this.status = MechanicStatus.initial,
    this.mechanics = const [],
    this.message,
  });

  MechanicState copyWith({
    MechanicStatus? status,
    List<Mechanic>? mechanics,
    String? message,
  }) {
    return MechanicState(
      status: status ?? this.status,
      mechanics: mechanics ?? this.mechanics,
      message: message ?? this.message,
    );
  }
}

class MechanicCubit extends Cubit<MechanicState> {
  final MechanicRepository repository;
  MechanicCubit(this.repository) : super(MechanicState());
  Future<void> getAll() async {
    emit(state.copyWith(status: MechanicStatus.loading));
    try {
      final data = await repository.getAllMechanic();
      emit(state.copyWith(mechanics: data, status: MechanicStatus.success));
    } catch (e) {
      emit(
        state.copyWith(message: e.toString(), status: MechanicStatus.failure),
      );
    }
  }
}
