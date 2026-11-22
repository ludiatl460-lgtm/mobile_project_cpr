import 'package:customer_app/feature/data/datasources/bill_remote_datasource.dart';
import 'package:customer_app/feature/data/models/bill_model.dart';
import 'package:customer_app/feature/domain/entities/bill.dart';
import 'package:customer_app/feature/domain/repositories/bill_repository.dart';

class BillRepositoryImpl implements BillRepository {
  final BillRemoteDatasource remote;
  BillRepositoryImpl(this.remote);

  @override
  Future<List<Bill>> getAllBills() => remote.getAllBills();

  @override
  Future<Bill> createBill(Bill bill) {
    final model = BillModel.fromEntity(bill);
    return remote.createBill(model);
  }

  @override
  Future<Bill> updateBill(Bill bill) {
    final model = BillModel.fromEntity(bill);
    return remote.createBill(model);
  }
}
