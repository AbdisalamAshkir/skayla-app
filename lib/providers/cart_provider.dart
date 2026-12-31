import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/cart_item.dart';

class CartProvider with ChangeNotifier {
  final Map<String, CartItem> _items = {};

  List<CartItem> get items => _items.values.toList();

  int get itemCount {
    int count = 0;
    _items.forEach((key, cartItem) {
      count += cartItem.quantity;
    });
    return count;
  }

  double get subtotal {
    double total = 0.0;
    _items.forEach((key, cartItem) {
      total += cartItem.product.price * cartItem.quantity;
    });
    return total;
  }

  double get total {
    // Assuming shipping is free for now based on the mockup.
    return subtotal;
  }

  void updateProducts(List<Product> products) {
    final productsById = {for (final product in products) product.id: product};
    final updatedItems = <String, CartItem>{};
    var changed = false;

    for (final entry in _items.entries) {
      final cartItem = entry.value;
      final product = productsById[entry.key];
      if (product == null) {
        changed = true;
        continue;
      }
      if (!_sameProduct(cartItem.product, product)) {
        updatedItems[entry.key] = CartItem(
          id: cartItem.id,
          product: product,
          attribute: cartItem.attribute,
          quantity: cartItem.quantity,
        );
        changed = true;
      } else {
        updatedItems[entry.key] = cartItem;
      }
    }

    if (changed) {
      _items
        ..clear()
        ..addAll(updatedItems);
      notifyListeners();
    }
  }

  bool _sameProduct(Product first, Product second) {
    return first.title == second.title &&
        first.category == second.category &&
        first.price == second.price &&
        first.image == second.image &&
        first.description == second.description;
  }

  void addToCart(Product product, {String attribute = ''}) {
    if (_items.containsKey(product.id)) {
      // increase quantity
      _items.update(
        product.id,
        (existingCartItem) => CartItem(
          id: existingCartItem.id,
          product: existingCartItem.product,
          attribute: existingCartItem.attribute,
          quantity: existingCartItem.quantity + 1,
        ),
      );
    } else {
      // add new item
      _items.putIfAbsent(
        product.id,
        () => CartItem(
          id: DateTime.now().toString(),
          product: product,
          attribute: attribute,
          quantity: 1,
        ),
      );
    }
    notifyListeners();
  }

  void incrementQuantity(String productId) {
    if (_items.containsKey(productId)) {
      _items.update(
        productId,
        (existingCartItem) => CartItem(
          id: existingCartItem.id,
          product: existingCartItem.product,
          attribute: existingCartItem.attribute,
          quantity: existingCartItem.quantity + 1,
        ),
      );
      notifyListeners();
    }
  }

  void decrementQuantity(String productId) {
    if (!_items.containsKey(productId)) return;

    if (_items[productId]!.quantity > 1) {
      _items.update(
        productId,
        (existingCartItem) => CartItem(
          id: existingCartItem.id,
          product: existingCartItem.product,
          attribute: existingCartItem.attribute,
          quantity: existingCartItem.quantity - 1,
        ),
      );
    } else {
      _items.remove(productId);
    }
    notifyListeners();
  }

  void removeItem(String productId) {
    _items.remove(productId);
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}
