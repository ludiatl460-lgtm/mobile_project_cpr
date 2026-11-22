import 'package:customer_app/feature/data/models/item_model.dart';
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
      date: DateTime.parse(json['date']),
      mechanicId: json['mechanicId'],
      mechanic: json['mechanic'],
      customerId: json['customerId'],
      customer: json['customer'],
      status: json['status'],
      address: json['address'],
      location: json['location'],
      items: (json['items'] as List)
          .map((item) => BillItemModel.fromJson(item))
          .toList(),
      repairCost: (json['repairCost'] as num).toDouble(),
      fee: (json['fee'] as num).toDouble(),
      sumTotal: (json['sumTotal'] as num).toDouble(),
      isPaid: json['isPaid'],
    );
  }

  // Model to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'mechanicId': mechanicId,
      'mechanic': mechanic,
      'customerId': customerId,
      'customer': customer,
      'status': status,
      'address': address,
      'location': location,
      'items': items.map((item) => item.toJson()).toList(),
      'repairCost': repairCost,
      'fee': fee,
      'sumTotal': sumTotal,
      'isPaid': isPaid,
    };
  }
}