import 'package:customer_app/core/network/dio_client.dart';
import 'package:customer_app/feature/data/models/user_model.dart';
import 'package:dio/dio.dart';

class UserRemoteDatasource {
  Future<UserModel> createUser(UserModel user) async {
    try {
      final res = await DioClient.dio.post("/user", data: user.toJson());
      return UserModel.fromJson(res.data);
    } on DioException catch (e) {
      print(e);
      throw Exception(e);
    }
  }
}
