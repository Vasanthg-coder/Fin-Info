import 'package:fin_info/screens/orders_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/db/cart_helper.dart';
import '../core/db/order_database.dart';
import '../providers/cart_provider.dart';

class PaymentScreen extends StatefulWidget {
  final double total;
  final double tax;
  final List<Map<String, dynamic>> cartItems;

  PaymentScreen({required this.total, required this.tax, required this.cartItems});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String paymentMethod = "Cash";
  bool isProcessing = false;

  final methods = ["Cash", "Card", "UPI", "Other"];

  Future<void> completePayment() async {
    setState(() => isProcessing = true);

    await Future.delayed(Duration(seconds: 2)); // Fake processing animation

    final db = OrderDB.instance;

    /// 1️⃣ Save Order
    int orderId = await db.insertOrder({
      "orderDate": DateTime.now().toIso8601String(),
      "total": widget.total,
      "tax": widget.tax,
      "status": "Completed"
    });

    /// 2️⃣ Save Items
    for (var item in widget.cartItems) {
      await db.insertOrderItem({
        "orderId": orderId,
        "itemName": item['name'],
        "size": item['size'],
        "price": item['price'],
        "qty": item['quantity'],
        "total": item['price'] * item['quantity'],
      });
    }

    /// 3️⃣ Save Payment Automatically (ID + Date + Calculated totals)
    await db.insertPayment(
      orderId: orderId,
      amount: widget.total,
      paymentType: paymentMethod,
    );

    /// 4️⃣ Clear Cart
    await CartDatabaseHelper.instance.clearCart();
    Provider.of<CartProvider>(context, listen: false).loadCartCount();

    setState(() => isProcessing = false);

    /// 5️⃣ Redirect
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => OrderHistoryScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final orange = Color(0xFFFF9800);

    return SafeArea(
      child: Scaffold(
        backgroundColor: Color(0xFFFFF3E0),
        appBar: AppBar(
          backgroundColor: orange,
          elevation: 0,
          title: Text("Make Payment", style: TextStyle(color: Colors.white)),
        ),
      
        body: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                "Total Payable: £${widget.total.toStringAsFixed(2)}",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: orange),
              ),
      
              SizedBox(height: 20),
      
              Text("Select Payment Method", style: TextStyle(fontSize: 16)),
      
              ...methods.map((m) => RadioListTile(
                    value: m,
                    groupValue: paymentMethod,
                    activeColor: orange,
                    onChanged: (v) => setState(() => paymentMethod = v!),
                    title: Text(m),
                  )),
      
              Spacer(),
      
              isProcessing
                  ? CircularProgressIndicator(color: orange)
                  : ElevatedButton(
                      onPressed: completePayment,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: orange,
                        minimumSize: Size(double.infinity, 55),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text("Confirm Payment", style: TextStyle(fontSize: 18,color: Colors.white),),
                    )
            ],
          ),
        ),
      ),
    );
  }
}
