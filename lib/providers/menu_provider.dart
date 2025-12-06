import 'package:flutter/material.dart';

// Simple Menu model
class Menu {
  final int menuId;
  final String name;

  Menu({required this.menuId, required this.name});
}

class MenuProvider with ChangeNotifier {
  final MenuRepository _repo = MenuRepository();

  List<Menu> _menus = [];
  bool _loading = false;
  int _selectedMenuId = 1; // default to first menu (Food)

  List<Menu> get menus => _menus;
  bool get loading => _loading;
  int get selectedMenuId => _selectedMenuId;

  Future<void> loadMenus() async {
    _loading = true;
    notifyListeners();

    // Fetch raw data from repository
    final data = await _repo.fetchMenu();

    // Convert Map<String, dynamic> to Menu objects
    _menus = data.map((e) => Menu(menuId: e['menuId'], name: e['menuName'])).toList();

    _loading = false;
    notifyListeners();
  }

  void selectMenu(int menuId) {
    _selectedMenuId = menuId;
    notifyListeners();
  }
}

// Dummy MenuRepository example (replace with your actual repository)
class MenuRepository {
  Future<List<Map<String, dynamic>>> fetchMenu() async {
    await Future.delayed(Duration(seconds: 1)); // simulate network/database delay
    return [
      {'menuId': 1, 'menuName': 'Food'},
      {'menuId': 2, 'menuName': 'Drinks'},
    ];
  }
}
