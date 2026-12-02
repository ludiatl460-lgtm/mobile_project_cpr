import 'package:customer_app/feature/domain/entities/user.dart';

class Customer {
  final String? id;
  final String name;
  final String? lastname;
  final String gender;
  final String contact;
  final String? email;
  final String? userId;
  final String? profile;
  final List<User>? users;

  Customer({
    this.id,
    required this.name,
    this.lastname,
    required this.gender,
    required this.contact,
    this.email,
    this.userId,
    this.profile,
    this.users,
  });
}
