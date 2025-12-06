class PaymentModel {
  final int paymentId;
  final int orderId;
  final String paymentDate;
  final double totalPaid;
  final String status;

  PaymentModel({
    required this.paymentId,
    required this.orderId,
    required this.paymentDate,
    required this.totalPaid,
    required this.status,
  });

  factory PaymentModel.fromMap(Map<String, dynamic> json) {
    return PaymentModel(
      paymentId: json['paymentId'],
      orderId: json['orderId'],
      paymentDate: json['paymentDate'],
      totalPaid:
          json['totalPaid'] is int ? json['totalPaid'].toDouble() : json['totalPaid'],
      status: json['status'] ?? "Unknown",
    );
  }
}
