class Category {
  final int catId;
  final String name;
  final int menuId;

  Category({
    required this.catId,
    required this.name,
    required this.menuId,
  });

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      catId: map['cat_id'],
      name: map['category_name'],
      menuId: map['menu_id'],
    );
  }
}
