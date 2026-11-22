import 'package:customer_app/feature/domain/entities/bill.dart';
import 'package:customer_app/feature/domain/repositories/bill_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum BillStatus { initial, loading, success, failure }

class BillState {
  final BillStatus status;
  final List<Bill> bills;
  final Bill? bill;
  final String? message;

  BillState({
    this.status = BillStatus.initial,
    this.bills = const [],
    this.bill,
    this.message,
  });

  BillState copyWith({
    BillStatus? status,
    List<Bill>? bills,
    Bill? bill,
    String? message,
  }) {
    return BillState(
      status: status ?? this.status,
      bills: bills ?? this.bills,
      bill: bill ?? this.bill,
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
      final data = await repository.getAllBills();
      emit(state.copyWith(status: BillStatus.success, bills: data));
    } catch (e) {
      emit(state.copyWith(status: BillStatus.failure, message: e.toString()));
    }
  }

  Future<void> create(Bill bill) async {
    emit(state.copyWith(status: BillStatus.loading));
    try {
      final newData = await repository.createBill(bill);
      emit(
        state.copyWith(
          status: BillStatus.success,
          bills: [...state.bills, newData],
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: BillStatus.failure, message: e.toString()));
    }
  }

  Future<void> update(Bill bill) async {
    emit(state.copyWith(status: BillStatus.loading));
    try {
      final updatedData = await repository.updateBill(bill);
      emit(state.copyWith(
        status: BillStatus.success,
        bills: state.bills.map((e) => e.id == bill.id ? updatedData : e).toList()
      ));
    } catch (e) {
       emit(state.copyWith(status: BillStatus.failure, message: e.toString()));
    }
  }
}
