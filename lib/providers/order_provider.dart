import 'package:flutter/material.dart';
import '../core/db/order_database.dart';
import '../models/order_history_model.dart';

class OrderProvider with ChangeNotifier {
  List<OrderModel> _orders = [];
  bool _isLoading = false;

  List<OrderModel> get orders => _orders;
  bool get isLoading => _isLoading;

  Future<void> fetchOrders() async {
    _isLoading = true;
    notifyListeners();

    final data = await OrderDB.instance.getOrderHistory();
    _orders = data.map((e) => OrderModel.fromMap(e)).toList();

    _isLoading = false;
    notifyListeners();
  }
}
