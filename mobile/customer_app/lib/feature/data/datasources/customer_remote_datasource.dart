import 'package:customer_app/core/network/dio_client.dart';
import 'package:customer_app/core/storage/token_storage.dart';
import 'package:customer_app/feature/data/models/customer_model.dart';
import 'package:dio/dio.dart';

class CustomerRemoteDatasource {
  Future<CustomerModel> getCustomerById(String id) async {
    try {
      final res = await DioClient.dio.get("/customer/${id}");
      return CustomerModel.fromJson(res.data);
    } on DioException catch (e) {
      print(e);
      throw Exception(e);
    }
  }

  Future<CustomerModel> createCustomer(CustomerModel customer) async {
    try {
      final res = await DioClient.dio.post(
        "/customer",
        data: customer.toJson(),
      );
      return CustomerModel.fromJson(res.data);
    } on DioException catch (e) {
      print(e.response?.data ?? e.message);
      throw Exception(
        e.response?.data is Map
            ? e.response!.data['message'] ?? e.response!.data.toString()
            : e.message ?? 'Create customer failed',
      );
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<CustomerModel> updateCustomer(CustomerModel customer) async {
    try {
      final id = await TokenStorage.getProfileId();
      final res = await DioClient.dio.patch(
        '/customer/$id',
        data: customer.toJson(),
      );
      return CustomerModel.fromJson(res.data);
    } on DioException catch (e) {
      throw Exception(
        e.response?.data['message'] ?? e.message ?? 'Update customer failed',
      );
    }
  }
}
