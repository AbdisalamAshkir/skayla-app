import '../models/product.dart';

class CartItem {
  final String id;
  final Product product;
  int quantity;
  final String attribute; // e.g., 'Size: Medium' or 'Color: Tan'

  CartItem({
    required this.id,
    required this.product,
    this.quantity = 1,
    this.attribute = '',
  });
}
