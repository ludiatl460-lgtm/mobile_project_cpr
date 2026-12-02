import 'package:heroman_app/feature/domain/entities/bill.dart';

abstract class BillRepository {
  Future<Bill> updateBill(Bill bill);
  Future<List<Bill>> getAllBill();
}
