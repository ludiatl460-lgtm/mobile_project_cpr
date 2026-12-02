import 'package:customer_app/feature/domain/entities/customer.dart';
import 'package:customer_app/feature/domain/entities/item.dart';
import 'package:customer_app/feature/domain/entities/mechanic.dart';

class Bill {
  final String? id;
  final DateTime date;
  final String? mechanicId;
  final Mechanic? mechanic;
  final String? customerId;
  final Customer? customer;
  final String status;
  final String address;
  final String location;
  final String? description;
  final List<String> problemImages;
  final List<BillItem> items;
  final double repairCost;
  final double fee;
  final double sumTotal;
  final bool isPaid;

  Bill({
    this.id,
    required this.date,
    this.mechanicId,
    this.mechanic,
    this.customerId,
    this.customer,
    required this.status,
    required this.address,
    required this.location,
    this.description,
    this.problemImages = const [],
    required this.items,
    required this.repairCost,
    required this.fee,
    required this.sumTotal,
    required this.isPaid,
  });
}
