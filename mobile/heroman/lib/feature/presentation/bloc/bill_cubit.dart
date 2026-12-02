import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:heroman_app/core/storage/token_storage.dart';
import 'package:heroman_app/feature/domain/entities/bill.dart';
import 'package:heroman_app/feature/domain/repositories/bill_repository.dart';

enum BillStatus { loading, initial, success, failure }

class BillState {
  final BillStatus status;
  final List<Bill> bills;
  final String? message;
  BillState({
    this.status = BillStatus.initial,
    this.bills = const [],
    this.message,
  });

  BillState copyWith({BillStatus? status, List<Bill>? bills, String? message}) {
    return BillState(
      status: status ?? this.status,
      bills: bills ?? this.bills,
      message: message ?? this.message,
    );
  }
}

class BillCubit extends Cubit<BillState> {
  final BillRepository repository;
  BillCubit(this.repository) : super(BillState());

  Future<void> getAll() async {
    emit(state.copyWith(status: BillStatus.loading));
    try {
      final id = await TokenStorage.getProfileId();
      final data = await repository.getAllBill();
      emit(
        state.copyWith(
          status: BillStatus.success,
          bills: data.where((item) => item.mechanicId == id).toList(),
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: BillStatus.failure, message: e.toString()));
    }
  }

  Future<Bill> update(Bill bill) async {
    emit(state.copyWith(status: BillStatus.loading));
    try {
      final updated = await repository.updateBill(bill);
      emit(
        state.copyWith(
          status: BillStatus.success,
          bills: state.bills.map((e) => e.id == bill.id ? updated : e).toList(),
        ),
      );
      return updated;
    } catch (e) {
      emit(state.copyWith(message: e.toString(), status: BillStatus.failure));
      rethrow;
    }
  }
}
