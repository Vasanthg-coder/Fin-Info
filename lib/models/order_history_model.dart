class OrderModel {
  final int id;
  final String orderDate;
  final double total;
  final String paymentType;
  final String status;

  OrderModel({
    required this.id,
    required this.orderDate,
    required this.total,
    required this.paymentType,
    required this.status,
  });

  factory OrderModel.fromMap(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'],
      orderDate: json['orderDate'],
      total: json['total'] is int ? json['total'].toDouble() : json['total'],
      paymentType: json['paymentType'] ?? 'N/A',
      status: json['status'] ?? 'Pending',
    );
  }
}
