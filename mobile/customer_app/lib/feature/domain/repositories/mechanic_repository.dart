import 'package:customer_app/feature/domain/entities/mechanic.dart';

abstract class MechanicRepository {
  Future<List<Mechanic>> getAllMechanic();
}
