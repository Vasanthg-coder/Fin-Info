import 'package:flutter/foundation.dart';
import '../core/db/order_database.dart';
import '../models/payment_model.dart';

class PaymentHistoryProvider with ChangeNotifier {
  List<PaymentModel> _payments = [];
  bool _isLoading = false;

  List<PaymentModel> get payments => _payments;
  bool get isLoading => _isLoading;

  Future<void> loadPayments() async {
    _isLoading = true;
    notifyListeners();

    final data = await OrderDB.instance.getAllPayments();
    _payments = data.map((e) => PaymentModel.fromMap(e)).toList();

    _isLoading = false;
    notifyListeners();
  }
}
