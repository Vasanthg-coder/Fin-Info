import 'package:flutter/material.dart';
import '../models/menu_item.dart';

class ProductCard extends StatelessWidget {
  final MenuItem item;
  final VoidCallback onTap;

  ProductCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
                child: Icon(Icons.fastfood, size: 60, color: Colors.grey)
            ),
            Text(item.name, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            SizedBox(height: 4),
            Text("₹ ${item.price.split(',')[0]}",
                style: TextStyle(fontSize: 14, color: Colors.green)),
          ],
        ),
      ),
    );
  }
}
