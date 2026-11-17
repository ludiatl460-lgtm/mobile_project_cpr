import 'package:customer_app/feature/domain/entities/job.dart';

abstract class JobRepository {
  Future<List<Job>> getAllJob();
}
