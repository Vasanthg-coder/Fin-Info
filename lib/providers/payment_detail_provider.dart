import 'package:flutter/material.dart';
import '../core/db/order_database.dart';
import '../models/payment_detail.dart';

class PaymentDetailProvider with ChangeNotifier {
  PaymentDetailModel? payment;
  bool isLoading = false;

  Future<void> loadPaymentDetail(int paymentId) async {
    isLoading = true;
    notifyListeners();

    final data = await OrderDB.instance.getSpecificPayment(paymentId);

    if (data.isNotEmpty) {
      payment = PaymentDetailModel.fromMap(data.first);
    }

    isLoading = false;
    notifyListeners();
  }
}
