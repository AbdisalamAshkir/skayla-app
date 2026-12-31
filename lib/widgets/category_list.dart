import 'package:flutter/material.dart';
import '../data/restaurant_menu.dart';

class CategoryList extends StatelessWidget {
  const CategoryList({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Categories',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              TextButton(
                onPressed: () {},
                child: const Text(
                  'See All',
                  style: TextStyle(color: Color(0xFF1B4D3E)),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(left: 20),
            itemCount: restaurantCategories.length,
            itemBuilder: (context, index) {
              final categoryName = restaurantCategories[index];
              final categoryIcon = switch (categoryName) {
                'Burgers' => Icons.lunch_dining_outlined,
                'Pizza' => Icons.local_pizza_outlined,
                'Chicken' => Icons.set_meal_outlined,
                'Rice' => Icons.rice_bowl_outlined,
                'Pasta' => Icons.dinner_dining_outlined,
                'Drinks' => Icons.local_drink_outlined,
                _ => Icons.category_outlined,
              };

              return Padding(
                padding: const EdgeInsets.only(right: 20),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: const BoxDecoration(
                        color: Color(0xFFE0EAE7),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        categoryIcon,
                        color: const Color(0xFF1B4D3E),
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      categoryName,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
