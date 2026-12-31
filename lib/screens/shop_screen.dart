import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/restaurant_menu.dart';
import '../providers/restaurant_menu_provider.dart';
import '../widgets/skayla_app_bar.dart';
import '../widgets/product_card.dart';

class SkaylaShopScreen extends StatefulWidget {
  final String? initialCategory;

  const SkaylaShopScreen({super.key, this.initialCategory});

  @override
  State<SkaylaShopScreen> createState() => _SkaylaShopScreenState();
}

class _SkaylaShopScreenState extends State<SkaylaShopScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    if (restaurantCategories.contains(widget.initialCategory)) {
      _selectedCategory = widget.initialCategory!;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SkaylaAppBar(),
            _buildSearchBar(),
            _buildCategoryFilters(),
            Expanded(child: _buildProductGrid()),
          ],
        ),
      ),
    );
  }

  // 🔍 SEARCH
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF0F5F3),
          borderRadius: BorderRadius.circular(15),
        ),
        child: TextField(
          controller: _searchController,
          onChanged: (query) => setState(() => _searchQuery = query),
          decoration: const InputDecoration(
            border: InputBorder.none,
            prefixIcon: Icon(Icons.search, color: Colors.grey),
            hintText: 'Search food',
            hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
            contentPadding: EdgeInsets.symmetric(vertical: 15),
          ),
        ),
      ),
    );
  }

  // 🔹 CATEGORY FILTERS
  Widget _buildCategoryFilters() {
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(left: 20),
        itemCount: restaurantCategories.length + 1,
        itemBuilder: (context, index) {
          final cat = index == 0 ? 'All' : restaurantCategories[index - 1];
          final isSelected = _selectedCategory == cat;

          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: InkWell(
              onTap: () {
                setState(() {
                  _selectedCategory = cat;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF1B4D3E) : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? Colors.transparent
                        : Colors.grey.shade300,
                  ),
                ),
                child: Center(
                  child: Text(
                    cat,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.black54,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProductGrid() {
    return Consumer<RestaurantMenuProvider>(
      builder: (context, menuProvider, child) {
        if (menuProvider.loading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (menuProvider.error != null) {
          return const Center(child: Text('Unable to load the menu.'));
        }

        final query = _searchQuery.trim().toLowerCase();
        final meals = menuProvider.products.where((meal) {
          final matchesCategory =
              _selectedCategory == 'All' || meal.category == _selectedCategory;
          final matchesSearch =
              query.isEmpty ||
              meal.title.toLowerCase().contains(query) ||
              meal.category.toLowerCase().contains(query) ||
              meal.description.toLowerCase().contains(query);
          return matchesCategory && matchesSearch;
        }).toList();

        if (meals.isEmpty) {
          return const Center(child: Text('No menu items found'));
        }

        return GridView.builder(
          padding: const EdgeInsets.all(20),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.62,
            crossAxisSpacing: 15,
            mainAxisSpacing: 20,
          ),
          itemCount: meals.length,
          itemBuilder: (context, index) {
            return ProductCard(product: meals[index], showAddButton: true);
          },
        );
      },
    );
  }
}
