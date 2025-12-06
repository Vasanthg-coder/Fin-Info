import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/category_provider.dart';
import '../providers/product_provider.dart';
import '../providers/menu_provider.dart';
import '../widgets/category_chip.dart';
import '../widgets/menu_card.dart';
import '../widgets/product_card.dart';
import 'product_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Color orange = Color(0xFFFF9800);
  final Color background = Color(0xFFFFF3E0);

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final menuProvider = Provider.of<MenuProvider>(context, listen: false);
      final catProvider = Provider.of<CategoryProvider>(context, listen: false);
      final productProvider = Provider.of<ProductProvider>(context, listen: false);

      menuProvider.loadMenus();
      catProvider.loadCategories();
      productProvider.loadProducts(0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final menuProvider = Provider.of<MenuProvider>(context);
    final categoryProvider = Provider.of<CategoryProvider>(context);
    final productProvider = Provider.of<ProductProvider>(context);

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              SizedBox(height: 10),

              /// 🔍 SEARCH BAR
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: orange.withOpacity(0.15),
                      blurRadius: 6,
                      offset: Offset(2, 3),
                    ),
                  ],
                ),
                child: TextField(
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.search, color: orange),
                    hintText: "Search items...",
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  ),
                ),
              ),

              SizedBox(height: 18),

              /// 🍔 MENU SWITCH BUTTONS
              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: menuProvider.menus.map((menu) {
                    IconData icon = menu.name.toLowerCase() == "food"
                        ? Icons.fastfood
                        : Icons.local_drink;

                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: MenuCard(
                        title: menu.name,
                        icon: icon,
                        selected: menuProvider.selectedMenuId == menu.menuId,
                        onTap: () {
                          menuProvider.selectMenu(menu.menuId);
                          categoryProvider.selectCategory(0);
                          productProvider.loadProducts(0, menuId: menu.menuId);
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),

              SizedBox(height: 12),

              /// 🏷 CATEGORY FILTER
              SizedBox(
                height: 50,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.only(left: 6),
                  itemCount: categoryProvider.categories
                          .where((cat) => cat.menuId == menuProvider.selectedMenuId)
                          .length +
                      1,
                  itemBuilder: (context, index) {
                    final filteredCategories = categoryProvider.categories
                        .where((cat) => cat.menuId == menuProvider.selectedMenuId)
                        .toList();

                    if (index == 0) {
                      return CategoryChip(
                        title: "All",
                        selected: categoryProvider.selectedCatId == 0,
                        onTap: () {
                          categoryProvider.selectCategory(0);
                          productProvider.loadProducts(0, menuId: menuProvider.selectedMenuId);
                        },
                      );
                    }

                    final cat = filteredCategories[index - 1];

                    return CategoryChip(
                      title: cat.name,
                      selected: categoryProvider.selectedCatId == cat.catId,
                      onTap: () {
                        categoryProvider.selectCategory(cat.catId);
                        productProvider.loadProducts(
                          cat.catId,
                          menuId: menuProvider.selectedMenuId,
                        );
                      },
                    );
                  },
                ),
              ),

              SizedBox(height: 10),

              /// 🛍 PRODUCT GRID
              Expanded(
                child: GridView.builder(
                  physics: BouncingScrollPhysics(),
                  padding: EdgeInsets.only(top: 10, bottom: 12),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.72,
                  ),
                  itemCount: productProvider.products.length,
                  itemBuilder: (context, index) {
                    final item = productProvider.products[index];

                    return ProductCard(
                      item: item,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProductDetailScreen(item: item),
                          ),
                        );
                      },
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
