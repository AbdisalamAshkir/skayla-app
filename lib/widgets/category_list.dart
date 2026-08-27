import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('products').snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const Center(child: Text("No categories found", style: TextStyle(color: Colors.grey)));
              }

              // Extract unique categories from products
              // Using a Set to avoid duplicates
              final Set<String> uniqueCategoriesSet = {};
              for (var doc in snapshot.data!.docs) {
                final data = doc.data() as Map<String, dynamic>;
                if (data.containsKey('category') && data['category'] != null && data['category'] != '') {
                  uniqueCategoriesSet.add(data['category'].toString());
                }
              }

              final List<String> uniqueCategories = uniqueCategoriesSet.toList();
              
              if (uniqueCategories.isEmpty) {
                 return const Center(child: Text("No categories found", style: TextStyle(color: Colors.grey)));
              }

              return ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(left: 20),
                itemCount: uniqueCategories.length,
                itemBuilder: (context, index) {
                  final String categoryName = uniqueCategories[index];
                  
                  // Quick mapping for icons based on text
                  IconData catIcon = Icons.category_outlined;
                  if (categoryName.toLowerCase().contains('decor')) catIcon = Icons.home_outlined;
                  if (categoryName.toLowerCase().contains('paint')) catIcon = Icons.format_paint_outlined;
                  if (categoryName.toLowerCase().contains('resin')) catIcon = Icons.water_drop_outlined;
                  if (categoryName.toLowerCase().contains('silicone')) catIcon = Icons.cookie_outlined;
                  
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
                            catIcon,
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
              );
            },
          ),
        ),
      ],
    );
  }
}
