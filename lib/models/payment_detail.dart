class PaymentDetailModel {
  final int paymentId;
  final int orderId;
  final String paymentDate;
  final double amount;
  final double tips;
  final double discount;
  final double totalPaid;
  final String paymentType;
  final String status;

  PaymentDetailModel({
    required this.paymentId,
    required this.orderId,
    required this.paymentDate,
    required this.amount,
    required this.tips,
    required this.discount,
    required this.totalPaid,
    required this.paymentType,
    required this.status,
  });

  factory PaymentDetailModel.fromMap(Map<String, dynamic> json) {
    return PaymentDetailModel(
      paymentId: json['paymentId'],
      orderId: json['orderId'],
      paymentDate: json['paymentDate'],
      amount: json['amount'] is int ? (json['amount']).toDouble() : json['amount'],
      tips: json['tips'] is int ? (json['tips']).toDouble() : json['tips'],
      discount: json['discount'] is int ? (json['discount']).toDouble() : json['discount'],
      totalPaid: json['totalPaid'] is int ? (json['totalPaid']).toDouble() : json['totalPaid'],
      paymentType: json['paymentType'],
      status: json['status'],
    );
  }
}
