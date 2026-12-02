import 'package:heroman_app/feature/domain/entities/bill.dart';
import 'package:heroman_app/feature/domain/repositories/bill_repository.dart';

class UpdateBill {
  final BillRepository repository;
  UpdateBill(this.repository);

  Future<Bill> call(Bill bill) {
    return repository.updateBill(bill);
  }
}
