class Product {
  final String id;
  final String title;
  final String category;
  final double price;
  final String image;

  Product({
    required this.id,
    required this.title,
    required this.category,
    required this.price,
    required this.image,
  });

  factory Product.fromFirestore(Map<String, dynamic> data, String id) {
    return Product(
      id: id,
      title: data['name'] ?? data['title'] ?? '',
      category: data['category'] ?? '',
      price: _parsePrice(data['price']),
      image: data['image'] ?? '',
    );
  }

  static double _parsePrice(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
}