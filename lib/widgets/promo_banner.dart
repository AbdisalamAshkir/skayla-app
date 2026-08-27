import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PromoBanner extends StatefulWidget {
  final String searchQuery;
  
  const PromoBanner({
    super.key, 
    this.searchQuery = '',
  });

  @override
  State<PromoBanner> createState() => _PromoBannerState();
}

class _PromoBannerState extends State<PromoBanner> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: FirebaseFirestore.instance.collection('products').snapshots(),
      builder: (context, AsyncSnapshot snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        var allProducts = snapshot.data.docs;
        
        // Filter the products based on the search query
        var products = widget.searchQuery.isEmpty 
          ? allProducts 
          : allProducts.where((doc) {
              var data = doc.data() as Map<String, dynamic>;
              String title = (data['title'] ?? '').toString().toLowerCase();
              String category = (data['category'] ?? '').toString().toLowerCase();
              String query = widget.searchQuery.toLowerCase();
              return title.contains(query) || category.contains(query);
            }).toList();

        if (products.isEmpty) {
          return const SizedBox.shrink(); // Hide the banner if no products match the search
        }

        return Column(
          children: [
            SizedBox(
              height: 180, // combined height for banner and padding
              child: PageView.builder(
                controller: _pageController,
                itemCount: products.length,
                onPageChanged: (int page) {
                  setState(() {
                    _currentPage = page;
                  });
                },
                itemBuilder: (context, index) {
                  var product = products[index];
                  var data = product.data() as Map<String, dynamic>;

                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      image: DecorationImage(
                        image: NetworkImage(data['image'] ?? ''), // 🔥 from products
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.center,
                          colors: [
                            Colors.black.withOpacity(0.8),
                            Colors.transparent,
                          ],
                        ),
                      ),
                      alignment: Alignment.bottomLeft,
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        data['title'] ?? '',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  );
                },
              ),
            ),

            // 🔵 Dots indicator (like your UI)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                products.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: index == _currentPage ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: index == _currentPage
                        ? Colors.black
                        : Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),
          ],
        );
      },
    );
  }
}