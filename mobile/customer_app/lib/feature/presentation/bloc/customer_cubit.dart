import 'package:customer_app/core/storage/token_storage.dart';
import 'package:customer_app/feature/domain/entities/customer.dart';
import 'package:customer_app/feature/domain/repositories/customer_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum CustomerStatus { initial, loading, success, failure }

class CustomerState {
  final CustomerStatus status;
  final Customer? customer;
  final String? message;

  const CustomerState({
    this.status = CustomerStatus.initial,
    this.customer,
    this.message,
  });

  CustomerState copyWith({
    CustomerStatus? status,
    Customer? customer,
    String? message,
  }) {
    return CustomerState(
      status: status ?? this.status,
      customer: customer ?? this.customer,
      message: message ?? this.message,
    );
  }
}

class CustomerCubit extends Cubit<CustomerState> {
  final CustomerRepository repository;
  CustomerCubit(this.repository) : super(CustomerState());
  Future<void> create(Customer customer) async {
    emit(state.copyWith(status: CustomerStatus.loading));
    try {
      await repository.createCustomer(customer);
      emit(state.copyWith(status: CustomerStatus.success));
    } catch (e) {
      emit(
        state.copyWith(status: CustomerStatus.failure, message: e.toString()),
      );
    }
  }

  Future<void> getById() async {
    emit(state.copyWith(status: CustomerStatus.loading));
    try {
      final customerId = await TokenStorage.getProfileId();
      final data = await repository.getCustomerById(customerId ?? "");
      emit(state.copyWith(customer: data, status: CustomerStatus.success));
    } catch (e) {
      emit(
        state.copyWith(status: CustomerStatus.failure, message: e.toString()),
      );
    }
  }

  Future<void> update(Customer customer) async {
    emit(state.copyWith(status: CustomerStatus.loading));
    try {
      final updated = await repository.updateCustomer(customer);
      emit(state.copyWith(status: CustomerStatus.success, customer: updated));
    } catch (e) {
      emit(
        state.copyWith(status: CustomerStatus.failure, message: e.toString()),
      );
    }
  }
}
