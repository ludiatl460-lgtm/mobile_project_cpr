import 'package:customer_app/feature/domain/entities/bill.dart';

abstract class BillRepository {
  Future<List<Bill>> getAllBills();
  Future<Bill> createBill(Bill bill);
  Future<Bill> updateBill(Bill bill);
}
