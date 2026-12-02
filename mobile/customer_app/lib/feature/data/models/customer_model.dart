import 'package:customer_app/feature/data/models/user_model.dart';
import 'package:customer_app/feature/domain/entities/customer.dart';

class CustomerModel extends Customer {
  CustomerModel({
    super.id,
    required super.name,
    super.lastname,
    required super.gender,
    required super.contact,
    super.email,
    super.userId,
    super.profile,
    super.users,
  });

  factory CustomerModel.fromEntity(Customer customer) {
    return CustomerModel(
      id: customer.id,
      name: customer.name,
      lastname: customer.lastname,
      gender: customer.gender,
      contact: customer.contact,
      email: customer.email,
      userId: customer.userId,
      profile: customer.profile,
    );
  }

  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    return CustomerModel(
      id: json["id"]?.toString(),
      name: json["name"] ?? '',
      lastname: json["lastname"],
      gender: json["gender"] ?? '',
      contact: json["contact"] ?? '',
      email: json["email"]?.toString(),
      userId: json["userId"]?.toString(),
      profile: json["profile"]?.toString(),
      users: (json["users"] as List<dynamic>?)
          ?.map((e) => UserModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{
      "name": name,
      "lastname": lastname,
      "gender": gender,
      "contact": contact,
      "userId": userId,
      "profile": profile,
    };
    if (email != null && email!.trim().isNotEmpty) {
      data['email'] = email;
    }
    return data;
  }
}
