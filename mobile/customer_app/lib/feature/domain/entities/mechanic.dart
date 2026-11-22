import 'package:customer_app/feature/domain/entities/job.dart';

class Mechanic {
  final String? id;
  final String laoName;
  final String? laoLastName;
  final String engName;
  final String? engLastName;
  final String gender;
  final DateTime birth;
  final String presentAddress;
  final String bornAddress;
  final String? jobId;
  final String? skill;
  final String cv;
  final int experience;
  final List<String> portfolio;
  final String documentType;
  final String documentNo;
  final DateTime issueDate;
  final DateTime expiryDate;
  final List<String> documentImage;
  final String? certificate;
  final String status;
  final String? rejectedRemark;
  final String? userId;
  final String email;
  final String tel;
  final bool isActive;
  final String? profile;
  final Job? job;

  Mechanic({
    this.id,
    required this.laoName,
    this.laoLastName,
    required this.engName,
    this.engLastName,
    required this.gender,
    required this.birth,
    required this.presentAddress,
    required this.bornAddress,
    this.jobId,
    this.skill,
    required this.cv,
    required this.experience,
    required this.portfolio,
    required this.documentType,
    required this.documentNo,
    required this.issueDate,
    required this.expiryDate,
    required this.documentImage,
    this.certificate,
    required this.status,
    this.rejectedRemark,
    this.userId,
    required this.email,
    required this.tel,
    required this.isActive,
    this.profile,
    this.job
  });
}
