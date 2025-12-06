import 'package:flutter/material.dart';

import '../core/db/order_database.dart';

class OrderDetailsScreen extends StatelessWidget {
  final int orderId;
  OrderDetailsScreen({required this.orderId});

  final Color backgroundColor = Color(0xFFFFF3E0);
  final Color primaryOrange = Color(0xFFFF9800);

  String _formatDate(String iso) {
    final date = DateTime.parse(iso);
    return "${date.day}/${date.month}/${date.year}";
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: FutureBuilder(
        future: Future.wait([
          OrderDB.instance.getOrderDetails(orderId),
          OrderDB.instance.getPaymentDetails(orderId),
          OrderDB.instance.getOrderHistory(),
        ]),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Scaffold(
              backgroundColor: backgroundColor,
              body: Center(child: CircularProgressIndicator(color: primaryOrange)),
            );
          }
      
          final items = snapshot.data![0];
          final payment = snapshot.data![1][0];
          final order = snapshot.data![2].firstWhere((o) => o["id"] == orderId);
      
          return Scaffold(
            backgroundColor: backgroundColor,
      
            appBar: AppBar(
              backgroundColor: primaryOrange,
              elevation: 0,
              title: Text("Order #$orderId", style: TextStyle(color: Colors.white)),
            ),
      
            body: Padding(
              padding: EdgeInsets.all(16),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
      
                    /// -------- ORDER INFO CARD --------
                    Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            blurRadius: 5,
                            offset: Offset(2, 3),
                            color: primaryOrange.withOpacity(0.3),
                          )
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Order Summary", 
                            style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold, color: primaryOrange
                            )
                          ),
                          SizedBox(height: 10),
                          rowTile("Order ID:", "#$orderId"),
                          rowTile("Date:", _formatDate(order["orderDate"])),
                          rowTile("Total Amount:", "£${order['total']}"),
                          rowTile("Status:", payment["status"]),
                        ],
                      ),
                    ),
      
                    SizedBox(height: 20),
      
                    /// ---------- ITEMS TABLE ----------
                    Text("Items", 
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    SizedBox(height: 10),
      
                    Table(
                      border: TableBorder.all(color: primaryOrange.withOpacity(0.5)),
                      columnWidths: {
                        0: FlexColumnWidth(3),
                        1: FlexColumnWidth(2),
                        2: FlexColumnWidth(1.5),
                        3: FlexColumnWidth(2),
                      },
                      children: [
                        TableRow(
                          decoration: BoxDecoration(color: primaryOrange.withOpacity(0.2)),
                          children: [
                            tableHeader("Item"),
                            tableHeader("Price"),
                            tableHeader("Qty"),
                            tableHeader("Total"),
                          ],
                        ),
                        ...items.map((item) => TableRow(children: [
                          tableCell(item['itemName']),
                          tableCell("£${item['price']}"),
                          tableCell(item['qty'].toString()),
                          tableCell("£${item['total']}"),
                        ])),
                      ],
                    ),
      
                    SizedBox(height: 25),
      
                    /// -------- PAYMENT DETAILS CARD --------
                    Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            blurRadius: 5,
                            offset: Offset(2, 3),
                            color: primaryOrange.withOpacity(0.3),
                          )
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Payment Details",
                            style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold, color: primaryOrange
                            )
                          ),
                          SizedBox(height: 10),
                          rowTile("Payment ID:", payment["paymentId"].toString()),
                          rowTile("Method:", payment["paymentType"]),
                          rowTile("Amount Payable:", "£${payment["amount"]}"),
                          rowTile("Tips:", "£${payment["tips"]}"),
                          rowTile("Discount:", "£${payment["discount"]}"),
                          rowTile("Total Paid:", "£${payment["totalPaid"]}"),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget rowTile(String title, String value) => Padding(
    padding: EdgeInsets.symmetric(vertical: 4),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: TextStyle(fontWeight: FontWeight.w500)),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold)),
      ],
    ),
  );

  Widget tableHeader(String text) => Padding(
    padding: EdgeInsets.all(8),
    child: Text(text, style: TextStyle(fontWeight: FontWeight.bold)),
  );

  Widget tableCell(String text) => Padding(
    padding: EdgeInsets.all(8),
    child: Text(text, textAlign: TextAlign.center),
  );
}
