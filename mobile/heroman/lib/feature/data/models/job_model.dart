
import 'package:heroman_app/feature/domain/entities/job.dart';

class JobModel extends Job {
  JobModel({super.id, required super.name});

  factory JobModel.fromJson(Map<String, dynamic> json) {
    return JobModel(
      id: json["id"],
      name: json["name"]
      );
  }
}
