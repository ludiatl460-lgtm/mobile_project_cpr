import 'package:customer_app/feature/domain/entities/customer.dart';

abstract class CustomerRepository {
  Future<Customer> getCustomerById(String id);
  Future<Customer> createCustomer(Customer customer);
  Future<Customer> updateCustomer(Customer customer);
}
