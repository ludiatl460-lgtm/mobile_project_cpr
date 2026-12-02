import 'package:customer_app/feature/data/datasources/customer_remote_datasource.dart';
import 'package:customer_app/feature/data/models/customer_model.dart';
import 'package:customer_app/feature/domain/entities/customer.dart';
import 'package:customer_app/feature/domain/repositories/customer_repository.dart';

class CustomerRepositoryImpl implements CustomerRepository {
  final CustomerRemoteDatasource remote;
  CustomerRepositoryImpl(this.remote);
  @override
  Future<Customer> getCustomerById(String id) => remote.getCustomerById(id);

  @override
  Future<Customer> createCustomer(Customer customer) {
    final model = CustomerModel.fromEntity(customer);
    return remote.createCustomer(model);
  }

  @override
  Future<Customer> updateCustomer(Customer customer) {
    final model = CustomerModel.fromEntity(customer);
    return remote.updateCustomer(model);
  }
}
