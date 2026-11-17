import 'package:customer_app/feature/domain/entities/customer.dart';
import 'package:customer_app/feature/domain/repositories/customer_repository.dart';

class CreateCustomerUsecase {
  final CustomerRepository repository;
  CreateCustomerUsecase(this.repository);

  Future<Customer> call(Customer customer) {
    return repository.createCustomer(customer);
  }
}
