import 'package:customer_app/feature/domain/entities/job.dart';
import 'package:customer_app/feature/domain/repositories/job_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum JobStatus { initial, loading, success, failure }

class JobState {
  final JobStatus status;
  final List<Job> jobs;
  final String? message;
  JobState({
    this.status = JobStatus.initial,
    this.jobs = const [],
    this.message,
  });

  JobState copyWith({JobStatus? status, List<Job>? jobs, String? message}) {
    return JobState(
      status: status ?? this.status,
      jobs: jobs ?? this.jobs,
      message: message ?? this.message,
    );
  }
}

class JobCubit extends Cubit<JobState> {
  final JobRepository repository;
  JobCubit(this.repository) : super(JobState());

  Future<void> getAll() async {
    emit(state.copyWith(status: JobStatus.loading));
    try {
      final data = await repository.getAllJob();
      emit(state.copyWith(
        status: JobStatus.success,
        jobs: data
      ));
    } catch (e) {
      emit(state.copyWith(status: JobStatus.failure, message: e.toString()));
    }
  }
}
