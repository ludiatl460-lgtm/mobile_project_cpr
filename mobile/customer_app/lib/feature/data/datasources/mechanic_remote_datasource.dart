import 'package:customer_app/core/network/dio_client.dart';
import 'package:customer_app/feature/data/models/mechanic_model.dart';
import 'package:dio/dio.dart';

class MechanicRemoteDatasource {
  Future<List<MechanicModel>> getAllMechanic() async {
    try {
      final res = await DioClient.dio.get("/mechanic");
      List data = res.data;
      return data.map((e) => MechanicModel.fromJson(e)).toList();
    } on DioException catch (e) {
      print(e);
      throw e;
    }
  }
}
