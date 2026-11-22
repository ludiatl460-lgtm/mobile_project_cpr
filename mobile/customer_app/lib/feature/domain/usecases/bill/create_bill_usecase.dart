import 'package:customer_app/feature/domain/entities/bill.dart';
import 'package:customer_app/feature/domain/repositories/bill_repository.dart';

class CreateBillUsecase {
  final BillRepository repository;
  CreateBillUsecase(this.repository);
  Future<Bill> call(Bill bill) {
    return repository.createBill(bill);
  }
}
