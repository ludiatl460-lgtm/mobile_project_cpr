import 'package:customer_app/feature/domain/entities/mechanic.dart';
import 'package:customer_app/feature/domain/repositories/mechanic_repository.dart';

class GetAllMechanicUsecase {
  final MechanicRepository repository;
  GetAllMechanicUsecase(this.repository);
  Future<List<Mechanic>> call() {
    return repository.getAllMechanic();
  }
}
