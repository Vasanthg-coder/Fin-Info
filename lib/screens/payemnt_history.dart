import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/payment_provider.dart';
import 'payment_detail_screen.dart';

class PaymentHistoryScreen extends StatefulWidget {
  @override
  State<PaymentHistoryScreen> createState() => _PaymentHistoryScreenState();
}

class _PaymentHistoryScreenState extends State<PaymentHistoryScreen> {
  final Color bg = Color(0xFFFFF3E0);
  final Color orange = Color(0xFFFF9800);

  @override
  void initState() {
    super.initState();
    Future.microtask(() =>
        Provider.of<PaymentHistoryProvider>(context, listen: false).loadPayments());
  }

  String formatDate(String iso) {
    try {
      final dt = DateTime.parse(iso);
      return "${dt.day}/${dt.month}/${dt.year}";
    } catch (_) {
      return iso;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<PaymentHistoryProvider>(context);
    final payments = provider.payments;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: orange,
        title: Text("Payment History", style: TextStyle(color: Colors.white)),
        elevation: 0,
      ),

      body: provider.isLoading
          ? Center(child: CircularProgressIndicator(color: orange))
          : payments.isEmpty
              ? Center(
                  child: Text(
                    "No Payments Found",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                  ),
                )
              : ListView.builder(
                  padding: EdgeInsets.all(14),
                  itemCount: payments.length,
                  itemBuilder: (context, index) {
                    final p = payments[index];

                    return GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              PaymentDetailsScreen(paymentId: p.paymentId),
                        ),
                      ),
                      child: Container(
                        margin: EdgeInsets.only(bottom: 14),
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: orange.withOpacity(0.2)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.orange.withOpacity(0.15),
                              blurRadius: 6,
                              offset: Offset(2, 3),
                            )
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 45,
                              height: 45,
                              decoration: BoxDecoration(
                                color: orange.withOpacity(0.15),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.payments, color: orange, size: 22),
                            ),

                            SizedBox(width: 14),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Payment #${p.paymentId}",
                                    style: TextStyle(
                                        fontSize: 17, fontWeight: FontWeight.bold),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    "Order #${p.orderId} • ${formatDate(p.paymentDate)}",
                                    style: TextStyle(
                                        fontSize: 14, color: Colors.grey.shade700),
                                  ),
                                  SizedBox(height: 12),

                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        "£${p.totalPaid.toStringAsFixed(2)}",
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: orange,
                                        ),
                                      ),

                                      Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 5),
                                        decoration: BoxDecoration(
                                          color: p.status == "Completed"
                                              ? Colors.green.shade100
                                              : Colors.red.shade100,
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          p.status,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: p.status == "Completed"
                                                ? Colors.green.shade800
                                                : Colors.red.shade800,
                                          ),
                                        ),
                                      )
                                    ],
                                  )
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
