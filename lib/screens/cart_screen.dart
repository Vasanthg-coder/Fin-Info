import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../core/db/cart_helper.dart';
import 'payment_screen.dart';

class CartPage extends StatefulWidget {
  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  List<Map<String, dynamic>> cartItems = [];
  final double taxRate = 0.125;

  final Color backgroundColor = Color(0xFFFFF3E0); // light orange
  final Color primaryOrange = Color(0xFFFF9800); // main orange
  final Color softOrange = Color(0xFFFFCC80); // softer shade

  @override
  void initState() {
    super.initState();
    loadCart();
  }

  Future<void> loadCart() async {
    cartItems = await CartDatabaseHelper.instance.getCartItems();
    setState(() {});
  }

  Future<void> updateQty(int index, int change) async {
    int newQty = cartItems[index]['quantity'] + change;
    if (newQty < 1) return;

    await CartDatabaseHelper.instance
        .updateQuantity(cartItems[index]['id'], newQty);
    await loadCart();
    Provider.of<CartProvider>(context, listen: false).loadCartCount();
  }

  Future<void> deleteItem(int id) async {
    await CartDatabaseHelper.instance.removeItem(id);
    await loadCart();
    Provider.of<CartProvider>(context, listen: false).loadCartCount();
  }

  double get subtotal {
    return cartItems.fold(
        0, (sum, item) => sum + (item['price'] * item['quantity']));
  }

  @override
  Widget build(BuildContext context) {
    double tax = subtotal * taxRate;
    double total = subtotal + tax;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: primaryOrange,
        elevation: 0,
        title: Text("My Cart", style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: cartItems.isEmpty
          ? Center(
              child: Text(
                "Your cart is empty",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    itemCount: cartItems.length,
                    padding: EdgeInsets.all(12),
                    separatorBuilder: (_, __) => SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = cartItems[index];
                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: softOrange),
                          boxShadow: [
                            BoxShadow(
                              blurRadius: 4,
                              offset: Offset(1, 2),
                              color: Colors.orange.shade100.withOpacity(0.4),
                            )
                          ],
                        ),
                        padding: EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            /// ITEM + REMOVE
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    item['name'],
                                    style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(Icons.close,
                                      size: 22, color: Colors.red),
                                  onPressed: () => deleteItem(item['id']),
                                )
                              ],
                            ),

                            if (item['size'] != null && item['size'] != "")
                              Text(
                                "Size: ${item['size']}",
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 14,
                                ),
                              ),

                            SizedBox(height: 10),

                            /// PRICE + QTY
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "£${(item['price'] * item['quantity']).toStringAsFixed(2)}",
                                  style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w600,
                                      color: primaryOrange),
                                ),

                                /// Qty Controller
                                Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(30),
                                    color: softOrange.withOpacity(0.4),
                                  ),
                                  padding: EdgeInsets.symmetric(horizontal: 6),
                                  child: Row(
                                    children: [
                                      IconButton(
                                        icon: Icon(Icons.remove, size: 20),
                                        onPressed: () => updateQty(index, -1),
                                      ),
                                      Text(item['quantity'].toString(),
                                          style: TextStyle(fontSize: 18)),
                                      IconButton(
                                        icon: Icon(Icons.add, size: 20),
                                        onPressed: () => updateQty(index, 1),
                                      ),
                                    ],
                                  ),
                                )
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                /// TOTAL SECTION
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border(top: BorderSide(color: softOrange)),
                  ),
                  child: Column(
                    children: [
                      _summary("Subtotal", subtotal),
                      _summary("Tax (12.5%)", tax),
                      Divider(),
                      _summary("Total (Incl Tax)", total, bold: true),
                      SizedBox(height: 18),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryOrange,
                          minimumSize: Size(double.infinity, 55),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PaymentScreen(
                                total: total,
                                tax: tax,
                                cartItems: cartItems,
                              ),
                            ),
                          );
                        },
                        child: Text("Proceed to Checkout",
                            style:
                                TextStyle(fontSize: 18, color: Colors.white)),
                      )
                    ],
                  ),
                )
              ],
            ),
    );
  }

  Widget _summary(String label, double value, {bool bold = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
          Text("£${value.toStringAsFixed(2)}",
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }
}
