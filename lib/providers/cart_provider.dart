import 'package:flutter/material.dart';
import '../core/db/cart_helper.dart';

class CartProvider extends ChangeNotifier {
  int cartCount = 0;

  Future<void> loadCartCount() async {
    cartCount = await CartDatabaseHelper.instance.getCartCount();
    notifyListeners();
  }

  Future<void> addToCart(Map<String, dynamic> item) async {
    await CartDatabaseHelper.instance.addToCart(item);
    await loadCartCount();
  }
}
