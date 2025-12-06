import 'package:flutter/material.dart';

import '../core/db/database_helper.dart';
import '../models/menu_item.dart';

class ProductProvider extends ChangeNotifier {
  List<MenuItem> products = [];

  Future<void> loadProducts(int catId, {int? menuId}) async {
    List<Map<String, dynamic>> data;

    if (catId == 0 && menuId == null) {
      data = await DatabaseHelper.instance.getAllMenuItems();
    } else if (catId == 0 && menuId != null) {
      data = await DatabaseHelper.instance.getItemsByMenu(menuId);
    } else if (catId != 0 && menuId != null) {
      data = await DatabaseHelper.instance.getItemsByCategoryAndMenu(catId, menuId);
    } else {
      data = await DatabaseHelper.instance.getItemsByCategory(catId);
    }

    products = data.map((e) => MenuItem.fromMap(e)).toList();
    notifyListeners();
  }
}
