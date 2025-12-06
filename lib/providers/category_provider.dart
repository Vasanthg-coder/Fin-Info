import 'package:flutter/material.dart';
import '../core/db/database_helper.dart';
import '../models/category.dart';

class CategoryProvider extends ChangeNotifier {
  List<Category> categories = [];
  int selectedCatId = 0;

  Future<void> loadCategories() async {
    final data = await DatabaseHelper.instance.getCategories();
    categories = data.map((e) => Category.fromMap(e)).toList();
    notifyListeners();
  }

  void selectCategory(int id) {
    selectedCatId = id;
    notifyListeners();
  }
}
