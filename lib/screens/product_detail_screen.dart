import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/menu_item.dart';
import '../providers/cart_provider.dart';

class ProductDetailScreen extends StatefulWidget {
  final MenuItem item;

  ProductDetailScreen({required this.item});

  @override
  _ProductDetailScreenState createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int selectedIndex = 0;

  final Color orange = Color(0xFFFF9800);
  final Color background = Color(0xFFFFF3E0);

  @override
  Widget build(BuildContext context) {
    List<String> sizes = widget.item.size?.split(",") ?? [];
    List<String> prices = widget.item.price.split(",");

    return Scaffold(
      backgroundColor: background,

      appBar: AppBar(
        title: Text(widget.item.name),
        backgroundColor: orange,
        elevation: 0,
      ),

      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              /// PRODUCT NAME
              Text(
                widget.item.name,
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),

              SizedBox(height: 20),

              /// SIZE SELECTOR
              if (sizes.isNotEmpty)
                Wrap(
                  spacing: 10,
                  children: List.generate(sizes.length, (index) {
                    bool selected = selectedIndex == index;
                    return ChoiceChip(
                      selectedColor: orange,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : Colors.black,
                        fontWeight: FontWeight.w500,
                      ),
                      label: Text(sizes[index].trim()),
                      selected: selected,
                      onSelected: (_) {
                        setState(() => selectedIndex = index);
                      },
                    );
                  }),
                ),

              SizedBox(height: 25),

              /// PRICE
              Text(
                "Price:",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
              ),
              SizedBox(height: 5),

              Text(
                "£${prices[selectedIndex].trim()}",
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: orange),
              ),

              Spacer(),

              /// ADD TO CART BUTTON
              Container(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: orange,
                    padding: EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text(
                    "Add to Cart",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold,color: Colors.white),
                  ),
                  onPressed: () async {
                    final cartProvider = Provider.of<CartProvider>(context, listen: false);

                    await cartProvider.addToCart({
                      'itemId': widget.item.itemId, // Use correct Item ID
                      'name': widget.item.name,
                      'size': sizes.isNotEmpty ? sizes[selectedIndex].trim() : '',
                      'price': double.parse(prices[selectedIndex]),
                    });

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("${widget.item.name} added to cart"),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                ),
              ),

            ],
          ),
        ),
      ),
    );
  }
}
