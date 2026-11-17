import 'package:customer_app/core/network/dio_client.dart';
import 'package:customer_app/feature/data/models/job_model.dart';
import 'package:dio/dio.dart';

class JobRemoteDatasource {
  Future<List<JobModel>> getAllJob() async {
    try {
      final res = await DioClient.dio.get("/job");
      List data = res.data;
      return data.map((e) => JobModel.fromJson(e)).toList();
    } on DioException catch (e) {
      print(e);
      throw Exception(e);
    }
  }
}
