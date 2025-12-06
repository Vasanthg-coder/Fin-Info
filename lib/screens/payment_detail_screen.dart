import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/payment_detail_provider.dart';

class PaymentDetailsScreen extends StatefulWidget {
  final int paymentId;

  PaymentDetailsScreen({required this.paymentId});

  @override
  State<PaymentDetailsScreen> createState() => _PaymentDetailsScreenState();
}

class _PaymentDetailsScreenState extends State<PaymentDetailsScreen> {
  final Color bg = Color(0xFFFFF3E0);
  final Color orange = Color(0xFFFF9800);

  @override
  void initState() {
    super.initState();
    Future.microtask(() =>
        Provider.of<PaymentDetailProvider>(context, listen: false)
            .loadPaymentDetail(widget.paymentId));
  }

  String formatDate(String raw) {
    try {
      final date = DateTime.parse(raw);
      return "${date.day}/${date.month}/${date.year}  •  ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}";
    } catch (_) {
      return raw;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<PaymentDetailProvider>(context);
    final payment = provider.payment;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: orange,
        title: Text("Payment #${widget.paymentId}", style: TextStyle(color: Colors.white)),
      ),

      body: provider.isLoading
          ? Center(child: CircularProgressIndicator(color: orange))
          : payment == null
              ? Center(child: Text("No Payment Details Found"))
              : Padding(
                  padding: EdgeInsets.all(16),
                  child: Table(
                    border: TableBorder.all(color: orange.withOpacity(0.5)),
                    children: [
                      row("Payment Date", formatDate(payment.paymentDate)),
                      row("Payment ID", formatDate(payment.paymentId.toString())),
                      row("Order ID", payment.orderId.toString()),
                      row("Amount", "£${payment.amount.toStringAsFixed(2)}"),
                      row("Tips", "£${payment.tips.toStringAsFixed(2)}"),
                      row("Discount", "£${payment.discount.toStringAsFixed(2)}"),
                      row("Total Paid", "£${payment.totalPaid.toStringAsFixed(2)}"),
                      row("Payment Type", payment.paymentType),
                      row("Status", payment.status),
                    ],
                  ),
                ),
    );
  }

  TableRow row(String key, String value) {
    return TableRow(children: [
      cell(key, bold: true),
      cell(value),
    ]);
  }

  Widget cell(String text, {bool bold = false}) => Padding(
        padding: EdgeInsets.all(10),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 16,
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      );
}
