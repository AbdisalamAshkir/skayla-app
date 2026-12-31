import 'package:flutter/material.dart';
import '../models/product.dart';

class FavoritesProvider with ChangeNotifier {
  final List<Product> _favoriteProducts = [];

  List<Product> get favoriteProducts => [..._favoriteProducts];

  void updateProducts(List<Product> products) {
    final productsById = {for (final product in products) product.id: product};
    var changed = false;

    for (var index = _favoriteProducts.length - 1; index >= 0; index--) {
      final product = productsById[_favoriteProducts[index].id];
      if (product == null) {
        _favoriteProducts.removeAt(index);
        changed = true;
      } else if (!_sameProduct(_favoriteProducts[index], product)) {
        _favoriteProducts[index] = product;
        changed = true;
      }
    }

    if (changed) notifyListeners();
  }

  bool _sameProduct(Product first, Product second) {
    return first.title == second.title &&
        first.category == second.category &&
        first.price == second.price &&
        first.image == second.image &&
        first.description == second.description;
  }

  bool isFavorite(String productId) {
    return _favoriteProducts.any((product) => product.id == productId);
  }

  void toggleFavorite(Product product) {
    final index = _favoriteProducts.indexWhere((p) => p.id == product.id);
    if (index >= 0) {
      _favoriteProducts.removeAt(index);
    } else {
      _favoriteProducts.add(product);
    }
    notifyListeners();
  }

  void removeFavorite(String productId) {
    _favoriteProducts.removeWhere((product) => product.id == productId);
    notifyListeners();
  }

  void clearFavorites() {
    _favoriteProducts.clear();
    notifyListeners();
  }
}
