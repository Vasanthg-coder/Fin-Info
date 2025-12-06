class MenuItem {
  final int itemId;
  final String name;
  final int catId;
  final int menuId;
  final String? size;
  final String price;

  MenuItem({
    required this.itemId,
    required this.name,
    required this.catId,
    required this.menuId,
    this.size,
    required this.price,
  });

  factory MenuItem.fromMap(Map<String, dynamic> map) {
    return MenuItem(
      itemId: map['item_id'],
      name: map['item_name'],
      catId: map['cat_id'],
      menuId: map['menu_id'],
      size: map['size'],
      price: map['price'],
    );
  }
}
