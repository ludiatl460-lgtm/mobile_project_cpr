import 'package:customer_app/core/network/dio_client.dart';
import 'package:customer_app/feature/data/models/bill_model.dart';
import 'package:dio/dio.dart';

class BillRemoteDatasource {
  Future<List<BillModel>> getAllBills() async {
    try {
      final res = await DioClient.dio.get("/bill");
      List data = res.data;
      return data.map((e) => BillModel.fromJson(e)).toList();
    } on DioException catch (e) {
      print(e);
      throw e;
    }
  }

  Future<BillModel> createBill(BillModel bill) async {
    try {
      final res = await DioClient.dio.post("/bill", data: bill.toJson());
      return BillModel.fromJson(res.data);
    } on DioException catch (e) {
      print(e);
      throw e;
    }
  }

  Future<BillModel> updateBill(BillModel bill) async {
    try {
      final res = await DioClient.dio.patch(
        '/bill/${bill.id}',
        data: bill.toJson(),
      );
      return BillModel.fromJson(res.data);
    } on DioException catch (e) {
      print(e);
      throw e;
    }
  }
}
