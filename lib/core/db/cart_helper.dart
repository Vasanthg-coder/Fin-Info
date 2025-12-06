import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class CartDatabaseHelper {
  static final CartDatabaseHelper instance = CartDatabaseHelper._internal();
  CartDatabaseHelper._internal();

  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), "cart.db");
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE cart(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            itemId INTEGER,
            name TEXT,
            size TEXT,
            price REAL,
            quantity INTEGER
          )
        ''');
      },
    );
  }

  Future<List<Map<String, dynamic>>> getCartItems() async {
    final db = await database;
    return await db.query("cart");
  }

  Future<void> addToCart(Map<String, dynamic> item) async {
    final db = await database;
    final existing = await db.query(
      "cart",
      where: "itemId = ? AND size = ?",
      whereArgs: [item['itemId'], item['size']],
    );

    if (existing.isNotEmpty) {
      int qty = (existing.first['quantity'] as int) + 1;
      await db.update(
        "cart",
        {'quantity': qty},
        where: "itemId = ? AND size = ?",
        whereArgs: [item['itemId'], item['size']],
      );
    } else {
      item['quantity'] = 1;
      await db.insert("cart", item);
    }
  }

  Future<void> updateQuantity(int id, int quantity) async {
    final db = await database;
    await db.update(
      "cart",
      {'quantity': quantity},
      where: "id = ?",
      whereArgs: [id],
    );
  }

  Future<void> removeItem(int id) async {
    final db = await database;
    await db.delete(
      "cart",
      where: "id = ?",
      whereArgs: [id],
    );
  }

  Future<int> getCartCount() async {
    final db = await database;
    final result = await db.rawQuery("SELECT SUM(quantity) as total FROM cart");
    return result.first['total'] != null ? result.first['total'] as int : 0;
  }

  Future<void> clearCart() async {
  final db = await database;
  await db.delete("cart");
}

}
