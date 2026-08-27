import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/product.dart';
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

          PromoBanner(searchQuery: _searchQuery),

          const SizedBox(height: 20), // ✅ spacing

          _buildFeaturedProducts(),

          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildFeaturedProducts() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Top Products',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF900000),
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
        ),

        // 🔥 PRODUCTS FROM FIREBASE
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('products')
              .orderBy('createdAt', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator()),
              );
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: Text("No products found.")),
              );
            }

            final allProducts = snapshot.data!.docs.map((doc) {
              return Product.fromFirestore(doc.data() as Map<String, dynamic>, doc.id);
            }).toList();

            // 🔍 FILTER BY SEARCH
            final displayProducts = _searchQuery.isEmpty
                ? allProducts
                : allProducts.where((p) {
                    return p.title
                            .toLowerCase()
                            .contains(_searchQuery.toLowerCase()) ||
                        p.category
                            .toLowerCase()
                            .contains(_searchQuery.toLowerCase());
                  }).toList();

            if (displayProducts.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(40),
                child: Center(
                    child: Text("No products match your search.")),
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
              itemCount: displayProducts.length,
              itemBuilder: (context, index) {
                return ProductCard(
                  product: displayProducts[index],
                  showAddButton: true, // ✅ IMPORTANT
                );
              },
            );
          },
        ),
      ],
    );
  }
}