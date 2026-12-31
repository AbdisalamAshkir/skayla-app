import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/restaurant_menu_provider.dart';
import '../widgets/skayla_app_bar.dart';
import '../widgets/search_bar.dart';
import '../widgets/promo_banner.dart';
import '../widgets/product_card.dart';

class SkaylaHomePage extends StatefulWidget {
  const SkaylaHomePage({super.key});

  @override
  State<SkaylaHomePage> createState() => _SkaylaHomePageState();
}

class _SkaylaHomePageState extends State<SkaylaHomePage> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SkaylaAppBar(),

          CustomSearchBar(
            onQueryChanged: (query) {
              setState(() {
                _searchQuery = query;
              });
            },
          ),

          const SizedBox(height: 20),
          _buildPopularMealsHeading(),

          Consumer<RestaurantMenuProvider>(
            builder: (context, menuProvider, child) {
              if (menuProvider.loading) {
                return const Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              if (menuProvider.error != null) {
                return const Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: Text('Unable to load the menu.')),
                );
              }

              final query = _searchQuery.trim().toLowerCase();
              final meals = menuProvider.products.where((meal) {
                return query.isEmpty ||
                    meal.title.toLowerCase().contains(query) ||
                    meal.category.toLowerCase().contains(query) ||
                    meal.description.toLowerCase().contains(query);
              }).toList();

              return Column(
                children: [
                  PromoBanner(meals: meals),
                  _buildPopularMeals(meals, hasSearchQuery: query.isNotEmpty),
                ],
              );
            },
          ),

          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildPopularMealsHeading() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Popular Meals',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1B4D3E),
            ),
          ),
          Row(
            children: const [
              Text(
                'See All',
                style: TextStyle(color: Colors.black87, fontSize: 13),
              ),
              Icon(
                Icons.arrow_forward_rounded,
                color: Colors.black87,
                size: 16,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPopularMeals(
    List<Product> meals, {
    required bool hasSearchQuery,
  }) {
    if (meals.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(40),
        child: Center(
          child: Text(
            hasSearchQuery
                ? 'No meals match your search.'
                : 'No menu items found.',
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        crossAxisSpacing: 15,
        mainAxisSpacing: 15,
      ),
      itemCount: meals.length,
      itemBuilder: (context, index) {
        return ProductCard(product: meals[index], showAddButton: true);
      },
    );
  }
}
