import 'package:customer_app/feature/domain/entities/bill.dart';
import 'package:customer_app/feature/domain/repositories/bill_repository.dart';

class UpdateBillUsecase {
  final BillRepository repository;
  UpdateBillUsecase(this.repository);
  Future<Bill> call(Bill bill) {
    return repository.updateBill(bill);
  }
}
