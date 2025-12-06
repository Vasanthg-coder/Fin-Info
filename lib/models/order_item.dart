class OrderItemModel {
  final int id;
  final int orderId;
  final String itemName;
  final String size;
  final double price;
  final int qty;
  final double total;

  OrderItemModel({
    required this.id,
    required this.orderId,
    required this.itemName,
    required this.size,
    required this.price,
    required this.qty,
    required this.total,
  });

  factory OrderItemModel.fromMap(Map<String, dynamic> map) {
    return OrderItemModel(
      id: map['id'],
      orderId: map['orderId'],
      itemName: map['itemName'] ?? "",
      size: map['size'] ?? "",
      price: (map['price'] as num).toDouble(),
      qty: map['qty'] ?? 1,
      total: (map['total'] as num).toDouble(),
    );
  }
}
