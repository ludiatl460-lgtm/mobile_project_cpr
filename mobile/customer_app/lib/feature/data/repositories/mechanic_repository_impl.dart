import 'package:customer_app/feature/data/datasources/mechanic_remote_datasource.dart';
import 'package:customer_app/feature/domain/entities/mechanic.dart';
import 'package:customer_app/feature/domain/repositories/mechanic_repository.dart';

class MechanicRepositoryImpl implements MechanicRepository {
  final MechanicRemoteDatasource remote;
  MechanicRepositoryImpl(this.remote);
  @override
  Future<List<Mechanic>> getAllMechanic() => remote.getAllMechanic();
}
