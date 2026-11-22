import 'package:customer_app/feature/domain/entities/bill.dart';
import 'package:customer_app/feature/domain/repositories/bill_repository.dart';

class GetAllBillUsecase {
  final BillRepository repository;
  GetAllBillUsecase(this.repository);
  Future<List<Bill>> call() {
    return repository.getAllBills();
  }
}
