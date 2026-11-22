import 'package:customer_app/feature/domain/entities/mechanic.dart';
import 'package:customer_app/feature/data/models/job_model.dart';

class MechanicModel extends Mechanic {
  MechanicModel({
    super.id,
    required super.laoName,
    super.laoLastName,
    required super.engName,
    super.engLastName,
    required super.gender,
    required super.birth,
    required super.presentAddress,
    required super.bornAddress,
    super.jobId,
    super.skill,
    required super.cv,
    required super.experience,
    required super.portfolio,
    required super.documentType,
    required super.documentNo,
    required super.issueDate,
    required super.expiryDate,
    required super.documentImage,
    super.certificate,
    required super.status,
    super.rejectedRemark,
    super.userId,
    required super.email,
    required super.tel,
    required super.isActive,
    super.profile,
    super.job,
  });

  factory MechanicModel.fromJson(Map<String, dynamic> json) {
    final jobJson = json['job'];

    return MechanicModel(
      id: (json['id'] ?? json['_id'])?.toString(),
      laoName: json['laoName']?.toString() ?? '',
      laoLastName: json['laoLastName']?.toString(),
      engName: json['engName']?.toString() ?? '',
      engLastName: json['engLastName']?.toString(),
      gender: json['gender']?.toString() ?? '',
      birth:
          DateTime.tryParse(json['birth']?.toString() ?? '') ?? DateTime.now(),
      presentAddress: json['presentAddress']?.toString() ?? '',
      bornAddress: json['bornAddress']?.toString() ?? '',
      jobId: json['jobId']?.toString(),
      skill: json['skill']?.toString(),
      cv: json['cv']?.toString() ?? '',
      experience: (json['experience'] as num?)?.toInt() ?? 0,
      portfolio: List<String>.from(json['portfolio'] ?? const []),
      documentType: json['documentType']?.toString() ?? '',
      documentNo: json['documentNo']?.toString() ?? '',
      issueDate:
          DateTime.tryParse(json['issueDate']?.toString() ?? '') ??
          DateTime.now(),
      expiryDate:
          DateTime.tryParse(json['expiryDate']?.toString() ?? '') ??
          DateTime.now(),
      documentImage: List<String>.from(json['documentImage'] ?? const []),
      certificate: json['certificate']?.toString(),
      status: json['status']?.toString() ?? '',
      rejectedRemark: json['rejectedRemark']?.toString(),
      userId: json['userId']?.toString(),
      email: json['email']?.toString() ?? '',
      tel: json['tel']?.toString() ?? '',
      isActive: json['isActive'] as bool? ?? false,
      profile: json['profile']?.toString(),
      job: jobJson is Map<String, dynamic> ? JobModel.fromJson(jobJson) : null,
    );
  }
}
