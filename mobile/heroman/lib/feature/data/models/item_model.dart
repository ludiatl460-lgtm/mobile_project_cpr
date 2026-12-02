
import 'package:heroman_app/feature/domain/entities/item.dart';

class BillItemModel extends BillItem {
  BillItemModel({
    required super.name,
    required super.price,
    required super.quantity,
    required super.total,
    super.description,
  });

  factory BillItemModel.fromEntity(BillItem item) {
    return BillItemModel(
      name: item.name,
      price: item.price,
      quantity: item.quantity,
      total: item.total,
      description: item.description,
    );
  }

  factory BillItemModel.fromJson(Map<String, dynamic> json) {
    return BillItemModel(
      name: json['name'],
      price: (json['price'] as num).toDouble(),
      quantity: json['quantity'],
      total: (json['total'] as num).toDouble(),
      description: json['description'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'price': price,
      'quantity': quantity,
      'total': total,
      'description': description,
    };
  }
}