import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:skayla_app/main.dart';
import 'package:skayla_app/models/product.dart';
import 'package:skayla_app/providers/cart_provider.dart';
import 'package:skayla_app/providers/favorites_provider.dart';
import 'package:skayla_app/providers/restaurant_menu_provider.dart';

void main() {
  testWidgets('Ashkir Restaurants home screen smoke test', (
    WidgetTester tester,
  ) async {
    final menuStream = StreamController<List<Product>>();
    final menuProvider = RestaurantMenuProvider(menuStream: menuStream.stream);
    final cartProvider = CartProvider();
    final favoritesProvider = FavoritesProvider();
    menuProvider.addListener(() {
      cartProvider.updateProducts(menuProvider.products);
      favoritesProvider.updateProducts(menuProvider.products);
    });

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: menuProvider),
          ChangeNotifierProvider.value(value: cartProvider),
          ChangeNotifierProvider.value(value: favoritesProvider),
        ],
        child: const SkaylaApp(),
      ),
    );

    expect(find.text('Ashkir Restaurants'), findsOneWidget);
    expect(find.text('Popular Meals'), findsOneWidget);

    const initialProduct = Product(
      id: 'menu-test-1',
      title: 'Test Burger',
      category: 'Burgers',
      price: 8.99,
      image: '',
    );
    menuStream.add([initialProduct]);
    await tester.pumpAndSettle();

    expect(find.text('Test Burger'), findsWidgets);
    expect(find.byIcon(Icons.menu), findsOneWidget);

    cartProvider.addToCart(initialProduct);
    favoritesProvider.toggleFavorite(initialProduct);
    const updatedProduct = Product(
      id: 'menu-test-1',
      title: 'Updated Meal',
      category: 'Pizza',
      price: 12,
      image: '',
      description: 'New description',
    );
    menuStream.add([updatedProduct]);
    await tester.pumpAndSettle();

    expect(cartProvider.items.single.product.title, 'Updated Meal');
    expect(cartProvider.subtotal, 12);
    expect(
      favoritesProvider.favoriteProducts.single.description,
      'New description',
    );

    menuStream.add([]);
    await tester.pumpAndSettle();

    expect(cartProvider.items, isEmpty);
    expect(favoritesProvider.favoriteProducts, isEmpty);

    await tester.pumpWidget(const SizedBox.shrink());
    await menuStream.close();
    menuProvider.dispose();
    cartProvider.dispose();
    favoritesProvider.dispose();
  });
}
