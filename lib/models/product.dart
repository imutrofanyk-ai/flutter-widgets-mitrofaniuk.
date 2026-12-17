enum ProductCategory { electronics, books, clothes, food }

/// Модель товару. Два товари вважаються однаковими, якщо збігається [id].
class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final ProductCategory category;

  /// Якщо null — картка показує іконку категорії замість фото.
  final String? imageUrl;

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    this.imageUrl,
  });

  @override
  bool operator ==(Object other) => other is Product && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
