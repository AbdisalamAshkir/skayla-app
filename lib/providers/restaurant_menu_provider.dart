import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/restaurant_menu.dart';
import '../models/product.dart';

class RestaurantMenuProvider extends ChangeNotifier {
  RestaurantMenuProvider({
    RestaurantMenuRepository? repository,
    Stream<List<Product>>? menuStream,
  }) {
    _subscription =
        (menuStream ??
                (repository ?? RestaurantMenuRepository()).watchMenuItems())
            .listen(
              (products) {
                _products = products;
                _loading = false;
                _error = null;
                notifyListeners();
              },
              onError: (Object error) {
                _loading = false;
                _error = error;
                notifyListeners();
              },
            );
  }

  late final StreamSubscription<List<Product>> _subscription;
  List<Product> _products = [];
  Object? _error;
  bool _loading = true;

  List<Product> get products => List.unmodifiable(_products);
  Object? get error => _error;
  bool get loading => _loading;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
