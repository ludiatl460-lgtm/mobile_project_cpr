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
    super.users,
  });

  factory CustomerModel.fromEntity(Customer customer) {
    return CustomerModel(
      name: customer.name,
      lastname: customer.lastname,
      gender: customer.gender,
      contact: customer.contact,
      email: customer.email,
      userId: customer.userId,
    );
  }

  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    return CustomerModel(
      name: json["name"],
      lastname: json["lastname"],
      gender: json["gender"],
      contact: json["contact"],
      email: json["email"],
      userId: json["userId"],
      users: (json["users"] as List<dynamic>?)
          ?.map((e) => UserModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "name": name,
      "lastname": lastname,
      "gender": gender,
      "contact": contact,
      "email": email,
      "userId": userId
    };
  }
}
