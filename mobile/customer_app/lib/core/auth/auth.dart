import 'package:customer_app/core/network/dio_client.dart';
import 'package:customer_app/core/storage/token_storage.dart';
import 'package:dio/dio.dart';

class Auth {
  /// Login ແລ້ວ return role ຂອງ user
  Future<String> authLogin(String username, String password) async {
    try {
      final response = await DioClient.dio.post(
        "/auth/login",
        data: {
          "username": username,
          "password": password,
        },
      );

      final data = response.data;
      final user = data['user'];

      await TokenStorage.saveSession(
        token: data['access_token'],
        userId: user['id'],
        username: user['username'],
        role: user['role'],
        profileId: user['profileId'],
      );

      return user['role'] as String;
    } on DioException {
      rethrow;
    }
  }

  Future<void> logout() async {
    await TokenStorage.clear();
  }
}