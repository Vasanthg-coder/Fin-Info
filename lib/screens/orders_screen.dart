import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/order_provider.dart';
import 'order_detail_screen.dart';

class OrderHistoryScreen extends StatefulWidget {
  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  final Color backgroundColor = Color(0xFFFFF3E0);
  final Color primaryOrange = Color(0xFFFF9800);

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration.zero, () {
      Provider.of<OrderProvider>(context, listen: false).fetchOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<OrderProvider>(context);
    final orders = provider.orders;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: primaryOrange,
        elevation: 0,
        title: Text(
          "Order History",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
      body: provider.isLoading
    ? Center(
        child: CircularProgressIndicator(
          color: primaryOrange,
        ),
      )
    : orders.isEmpty
        ? Center(
            child: Text(
              "No orders found",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
            ),
          )
  
          : ListView.builder(
              padding: EdgeInsets.all(12),
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];

                return Container(
                  margin: EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: primaryOrange.withOpacity(0.2)),
                    boxShadow: [
                      BoxShadow(
                        blurRadius: 6,
                        offset: Offset(1, 3),
                        color: Colors.orange.shade200.withOpacity(0.4),
                      )
                    ],
                  ),
                  child: ListTile(
                    contentPadding: EdgeInsets.all(14),
                    title: Text(
                      "Order #${order.id}",
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(order.orderDate),
                        SizedBox(height: 6),
                        Text("Payment: ${order.paymentType}"),
                        SizedBox(height: 6),
                        Text(
                          "£${order.total.toStringAsFixed(2)}",
                          style: TextStyle(
                              fontSize: 17,
                              color: primaryOrange,
                              fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 8),

                        /// STATUS BADGE
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: order.status == "Completed"
                                ? Colors.green.shade100
                                : Colors.orange.shade100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            order.status,
                            style: TextStyle(
                              color: order.status == "Completed"
                                  ? Colors.green.shade800
                                  : Colors.orange.shade800,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    trailing: Icon(Icons.arrow_forward_ios,
                        size: 18, color: primaryOrange),

                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              OrderDetailsScreen(orderId: order.id),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
