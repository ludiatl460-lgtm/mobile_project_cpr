import 'package:customer_app/feature/data/datasources/job_remote_datasource.dart';
import 'package:customer_app/feature/domain/entities/job.dart';
import 'package:customer_app/feature/domain/repositories/job_repository.dart';

class JobRepositoryImpl implements JobRepository {
  final JobRemoteDatasource remote;
  JobRepositoryImpl(this.remote);
  @override
  Future<List<Job>> getAllJob() => remote.getAllJob();
}
