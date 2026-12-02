import 'package:heroman_app/feature/data/datasources/bill_remote_datasource.dart';
import 'package:heroman_app/feature/data/models/bill_model.dart';
import 'package:heroman_app/feature/domain/entities/bill.dart';
import 'package:heroman_app/feature/domain/repositories/bill_repository.dart';

class BillRepositoryImpl implements BillRepository {
  final BillRemoteDatasource remote;
  BillRepositoryImpl(this.remote);

  @override
  Future<Bill> updateBill(Bill bill) {
    final model = BillModel.fromEntity(bill);
    return remote.updateBill(model);
  }

  @override
  Future<List<Bill>> getAllBill() => remote.getAllBill();
}
