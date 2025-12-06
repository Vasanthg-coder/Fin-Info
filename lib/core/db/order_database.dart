import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class OrderDB {
  static final OrderDB instance = OrderDB._internal();
  OrderDB._internal();

  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), "restaurant_orders.db");

    return await openDatabase(path, version: 2, onCreate: (db, version) async {

      /// ---------- ORDERS TABLE ----------
      await db.execute("""
        CREATE TABLE orders (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          orderDate TEXT,
          total REAL,
          tax REAL,
          status TEXT
        )
      """);

      /// ---------- ORDER ITEMS TABLE ----------
      await db.execute("""
        CREATE TABLE order_items (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          orderId INTEGER,
          itemName TEXT,
          size TEXT,
          price REAL,
          qty INTEGER,
          total REAL
        )
      """);

      /// ---------- PAYMENTS TABLE ----------
      await db.execute("""
        CREATE TABLE payments (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          paymentId INTEGER,
          paymentDate TEXT,
          orderId INTEGER,
          paymentType TEXT,
          amount REAL,
          tips REAL,
          discount REAL,
          totalPaid REAL,
          status TEXT
        )
      """);
    });
  }

  // ----------------- INSERT ORDER -----------------
  Future<int> insertOrder(Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert("orders", data);
  }

  // ----------------- INSERT ORDER ITEMS -----------------
  Future<void> insertOrderItem(Map<String, dynamic> data) async {
    final db = await database;
    await db.insert("order_items", data);
  }

  // ----------------- AUTO PAYMENT ID GENERATOR -----------------
  Future<int> _generatePaymentId() async {
    final db = await database;

    final result = await db.rawQuery("SELECT MAX(paymentId) as maxId FROM payments");

    final lastId = result.first["maxId"] as int?;
    return (lastId ?? 100) + 1; // increment
  }

  // ----------------- INSERT PAYMENT WITH AUTO DATE + ID -----------------
  Future<void> insertPayment({
    required int orderId,
    required double amount,
    required String paymentType,
    double tips = 0,
    double discount = 0,
    String status = "Completed",
  }) async {
    final db = await database;

    final autoPaymentId = await _generatePaymentId();
    final paymentDate = DateTime.now().toIso8601String();

    await db.insert("payments", {
      "paymentId": autoPaymentId,
      "paymentDate": paymentDate,
      "orderId": orderId,
      "paymentType": paymentType,
      "amount": amount,
      "tips": tips,
      "discount": discount,
      "totalPaid": amount - discount + tips,
      "status": status
    });
  }

  // ----------------- GET ORDER HISTORY -----------------
  Future<List<Map<String, dynamic>>> getOrderHistory() async {
    final db = await database;
    return await db.rawQuery("""
      SELECT orders.id, orders.orderDate, orders.total, payments.paymentType, payments.status
      FROM orders
      LEFT JOIN payments ON payments.orderId = orders.id
      ORDER BY orders.id DESC
    """);
  }

  // ----------------- GET ITEMS FOR AN ORDER -----------------
  Future<List<Map<String, dynamic>>> getOrderDetails(int orderId) async {
    final db = await database;
    return await db.query("order_items", where: "orderId = ?", whereArgs: [orderId]);
  }

  // ----------------- GET PAYMENT BY ORDER ID -----------------
  Future<List<Map<String, dynamic>>> getPaymentDetails(int orderId) async {
    final db = await database;
    return await db.query("payments", where: "orderId = ?", whereArgs: [orderId]);
  }

  // ----------------- GET ALL PAYMENTS -----------------
  Future<List<Map<String, dynamic>>> getAllPayments() async {
    final db = await database;
    return await db.query("payments", orderBy: "id DESC");
  }

  // ----------------- GET SINGLE PAYMENT -----------------
  Future<List<Map<String, dynamic>>> getSpecificPayment(int paymentId) async {
    final db = await database;
    return await db.query("payments", where: "paymentId = ?", whereArgs: [paymentId]);
  }
}
