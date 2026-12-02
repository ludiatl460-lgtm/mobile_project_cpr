import 'package:heroman_app/feature/domain/entities/bill.dart';
import 'package:heroman_app/feature/domain/repositories/bill_repository.dart';

class GetAllBill {
  final BillRepository repository;
  GetAllBill(this.repository);

  Future<List<Bill>> call() {
    return repository.getAllBill();
  }
}
