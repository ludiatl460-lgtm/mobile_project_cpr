import 'package:customer_app/feature/data/models/customer_model.dart';
import 'package:customer_app/feature/data/models/item_model.dart';
import 'package:customer_app/feature/data/models/mechanic_model.dart';
import 'package:customer_app/feature/domain/entities/bill.dart';

class BillModel extends Bill {
  BillModel({
    super.id,
    required super.date,
    super.mechanicId,
    super.mechanic,
    super.customerId,
    super.customer,
    required super.status,
    required super.address,
    required super.location,
    super.description,
    super.problemImages,
    required super.items,
    required super.repairCost,
    required super.fee,
    required super.sumTotal,
    required super.isPaid,
  });

  // Entity to Model
  factory BillModel.fromEntity(Bill bill) {
    return BillModel(
      id: bill.id,
      date: bill.date,
      mechanicId: bill.mechanicId,
      mechanic: bill.mechanic,
      customerId: bill.customerId,
      customer: bill.customer,
      status: bill.status,
      address: bill.address,
      location: bill.location,
      description: bill.description,
      problemImages: bill.problemImages,
      items: bill.items,
      repairCost: bill.repairCost,
      fee: bill.fee,
      sumTotal: bill.sumTotal,
      isPaid: bill.isPaid,
    );
  }

  // JSON to Model
  factory BillModel.fromJson(Map<String, dynamic> json) {
    return BillModel(
      id: json['id'],
      date: json['date'] == null
          ? DateTime.now()
          : DateTime.parse(json['date']),
      mechanicId: json['mechanicId']?.toString(),
      mechanic: json["mechanic"] is Map<String, dynamic>
          ? MechanicModel.fromJson(json["mechanic"])
          : null,
      customerId: json['customerId']?.toString(),
      customer: json['customer'] is Map<String, dynamic>
          ? CustomerModel.fromJson(json["customer"])
          : null,
      status: json['status'] ?? 'PENDING',
      address: json['address'] ?? '',
      location: json['location'] ?? '',
      description: json['description']?.toString(),
      problemImages: List<String>.from(json['problemImages'] ?? const []),
      items: ((json['items'] as List<dynamic>?) ?? const [])
          .map((item) => BillItemModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      repairCost: (json['repairCost'] as num? ?? 0).toDouble(),
      fee: (json['fee'] as num? ?? 0).toDouble(),
      sumTotal: (json['sumTotal'] as num? ?? 0).toDouble(),
      isPaid: json['isPaid'] == true,
    );
  }

  // Model to JSON
  Map<String, dynamic> toJson() {
    return {
      'mechanicId': mechanicId,
      'customerId': customerId,
      'status': status,
      'address': address,
      'location': location,
      'description': description,
      'problemImages': problemImages,
      'items': items.map((item) => item.toJson()).toList(),
      'repairCost': repairCost,
      'fee': fee,
      'sumTotal': sumTotal,
      'isPaid': isPaid,
    };
  }
}
