import 'package:dio/dio.dart';
import 'package:heroman_app/core/network/dio_client.dart';
import 'package:heroman_app/feature/data/models/bill_model.dart';

class BillRemoteDatasource {
  Future<List<BillModel>> getAllBill() async {
    try {
      final response = await DioClient.dio.get("/bill");
      List data = response.data;
      return data.map((e) => BillModel.fromJson(e)).toList();
    } on DioException catch (e) {
      print(e);
      throw Exception(e);
    }
  }

  Future<BillModel> updateBill(BillModel bill) async {
    try {
      final response = await DioClient.dio.patch(
        "/bill/${bill.id}",
        data: bill.toJson(),
      );
      return BillModel.fromJson(response.data);
    } catch (e) {
      print(e);
      throw Exception(e);
    }
  }
}
