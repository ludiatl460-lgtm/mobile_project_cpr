import 'package:customer_app/feature/domain/entities/job.dart';
import 'package:customer_app/feature/domain/repositories/job_repository.dart';

class GetJobUsecase {
  final JobRepository repository;
  GetJobUsecase(this.repository);
  Future<List<Job>> call() {
    return this.repository.getAllJob();
  }
}
