class BillItem {
  final String name;
  final double price;
  final int quantity;
  final double total;
  final String? description;

  BillItem({
    required this.name,
    required this.price,
    required this.quantity,
    required this.total,
    this.description,
  });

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
