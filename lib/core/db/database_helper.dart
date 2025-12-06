import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  factory DatabaseHelper() => instance;
  DatabaseHelper._internal();

  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, "restaurant.db");

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    // CATEGORY TABLE
    await db.execute("""
      CREATE TABLE categories (
        cat_id INTEGER PRIMARY KEY,
        category_name TEXT,
        menu_id INTEGER
      )
    """);

    // MENU ITEMS TABLE
    await db.execute("""
      CREATE TABLE menu_items (
        item_id INTEGER PRIMARY KEY,
        item_name TEXT,
        cat_id INTEGER,
        menu_id INTEGER,
        size TEXT,
        price TEXT
      )
    """);

    // INSERT CATEGORIES
    await db.insert("categories", {"cat_id": 1, "category_name": "Starters", "menu_id": 1});
    await db.insert("categories", {"cat_id": 2, "category_name": "Soft Drinks", "menu_id": 2});
    await db.insert("categories", {"cat_id": 3, "category_name": "Mains", "menu_id": 1});
    await db.insert("categories", {"cat_id": 4, "category_name": "Desserts", "menu_id": 2});
    await db.insert("categories", {"cat_id": 5, "category_name": "Hot Drinks", "menu_id": 2});

    // INSERT MENU ITEMS
    List<Map<String, dynamic>> items = [
      {"item_id": 1, "item_name": "Item1", "cat_id": 1, "menu_id": 1, "size": "Small, Large", "price": "1.50, 2.50"},
      {"item_id": 2, "item_name": "Item2", "cat_id": 1, "menu_id": 1, "size": null, "price": "3"},
      {"item_id": 3, "item_name": "Item3", "cat_id": 2, "menu_id": 2, "size": null, "price": "2.5"},
      {"item_id": 4, "item_name": "Item4", "cat_id": 2, "menu_id": 2, "size": null, "price": "1.5"},
      {"item_id": 5, "item_name": "Item5", "cat_id": 2, "menu_id": 1, "size": null, "price": "1"},
      {"item_id": 6, "item_name": "Item6", "cat_id": 3, "menu_id": 1, "size": "Small, Large", "price": "2.50, 3.6"},
      {"item_id": 7, "item_name": "Item7", "cat_id": 3, "menu_id": 1, "size": null, "price": "2.5"},
      {"item_id": 8, "item_name": "Item8", "cat_id": 4, "menu_id": 2, "size": "Small, Large", "price": "3.75, 6.5"},
      {"item_id": 9, "item_name": "Item9", "cat_id": 4, "menu_id": 2, "size": null, "price": "1.5"},
      {"item_id": 10, "item_name": "Item10", "cat_id": 5, "menu_id": 2, "size": null, "price": "2"},
    ];

    for (var item in items) {
      await db.insert("menu_items", item);
    }
  }

  // ---------------------------------------------
  // FETCH ALL MENU ITEMS
  // ---------------------------------------------
  Future<List<Map<String, dynamic>>> 
  
  getAllMenuItems() async {
    final db = await database;
    return await db.query("menu_items");
  }

  // ---------------------------------------------
  // FETCH ITEMS BY CATEGORY
  // ---------------------------------------------
  Future<List<Map<String, dynamic>>> getItemsByCategory(int catId) async {
    final db = await database;
    return await db.query(
      "menu_items",
      where: "cat_id = ?",
      whereArgs: [catId],
    );
  }

  // ---------------------------------------------
  // FETCH CATEGORIES
  // ---------------------------------------------
  Future<List<Map<String, dynamic>>> getCategories() async {
    final db = await database;
    return await db.query("categories");
  }

  // FETCH ITEMS BY MENU
Future<List<Map<String, dynamic>>> getItemsByMenu(int menuId) async {
  final db = await database;
  return await db.query(
    "menu_items",
    where: "menu_id = ?",
    whereArgs: [menuId],
  );
}


// FETCH ITEMS BY CATEGORY AND MENU
Future<List<Map<String, dynamic>>> getItemsByCategoryAndMenu(int catId, int menuId) async {
  final db = await database;
  return await db.query(
    "menu_items",
    where: "cat_id = ? AND menu_id = ?",
    whereArgs: [catId, menuId],
  );
}

}
