import 'package:customer_app/feature/domain/entities/customer.dart';
import 'package:customer_app/feature/domain/repositories/customer_repository.dart';

class GetCustomerByIdUsecase {
  final CustomerRepository repository;
  GetCustomerByIdUsecase(this.repository);

  Future<Customer> getCustomerById(String id) {
    return repository.getCustomerById(id);
  }
}
