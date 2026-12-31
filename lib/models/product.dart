class Product {
  final String id;
  final String title;
  final String category;
  final double price;
  final String image;
  final String description;

  const Product({
    required this.id,
    required this.title,
    required this.category,
    required this.price,
    required this.image,
    this.description = '',
  });

  factory Product.fromFirestore(Map<String, dynamic> data, String id) {
    return Product(
      id: id,
      title: (data['name'] ?? data['title'] ?? '').toString(),
      category: (data['category'] ?? '').toString(),
      price: _parsePrice(data['price']),
      image: (data['image'] ?? '').toString(),
      description: (data['description'] ?? '').toString(),
    );
  }

  static double _parsePrice(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
}
