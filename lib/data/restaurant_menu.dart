import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;

import '../models/product.dart';

const restaurantCategories = [
  'Burgers',
  'Pizza',
  'Chicken',
  'Rice',
  'Pasta',
  'Drinks',
];

const _cloudinaryCloudName = 'dcsqf8dst';
const _cloudinaryUploadPreset = 'skayla-web';

class RestaurantMenuRepository {
  RestaurantMenuRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Stream<List<Product>> watchMenuItems() {
    return _firestore
        .collection('products')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Product.fromFirestore(doc.data(), doc.id))
              .where(
                (product) => restaurantCategories.contains(product.category),
              )
              .toList(),
        );
  }

  Future<void> addMenuItem({
    required String name,
    required double price,
    required String description,
    required String category,
    Uint8List? imageBytes,
    String? imageFileName,
  }) async {
    final document = _firestore.collection('products').doc();
    final imageUrl = imageBytes == null
        ? null
        : await _uploadImage(imageBytes, imageFileName);

    await document.set({
      'name': name,
      'price': price,
      'description': description,
      'category': category,
      'image': imageUrl,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateMenuItem({
    required String productId,
    required String name,
    required double price,
    required String description,
    required String category,
    required String? existingImageUrl,
    Uint8List? imageBytes,
    String? imageFileName,
  }) async {
    final imageUrl = imageBytes == null
        ? existingImageUrl
        : await _uploadImage(imageBytes, imageFileName);

    await _firestore.collection('products').doc(productId).update({
      'name': name,
      'price': price,
      'description': description,
      'category': category,
      'image': imageUrl,
    });
  }

  Future<void> deleteMenuItem(String productId) {
    return _firestore.collection('products').doc(productId).delete();
  }

  Future<String> _uploadImage(Uint8List bytes, String? fileName) async {
    final sanitizedName = (fileName ?? 'menu_item.jpg')
        .split(RegExp(r'[/\\]'))
        .last
        .replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final safeName = sanitizedName.isEmpty ? 'menu_item.jpg' : sanitizedName;
    final request = http.MultipartRequest(
      'POST',
      Uri.parse(
        'https://api.cloudinary.com/v1_1/$_cloudinaryCloudName/image/upload',
      ),
    );
    request.fields['upload_preset'] = _cloudinaryUploadPreset;
    request.fields['cloud_name'] = _cloudinaryCloudName;
    request.files.add(
      http.MultipartFile.fromBytes('file', bytes, filename: safeName),
    );

    final response = await request.send();
    final responseBody = await response.stream.bytesToString();
    if (response.statusCode != 200) {
      throw Exception(
        'Cloudinary upload failed (${response.statusCode}): $responseBody',
      );
    }

    final responseData = jsonDecode(responseBody);
    if (responseData is! Map<String, dynamic>) {
      throw const FormatException('Cloudinary response is not a JSON object.');
    }
    final secureUrl = responseData['secure_url'];
    if (secureUrl is! String || secureUrl.isEmpty) {
      throw const FormatException(
        'Cloudinary response has no secure image URL.',
      );
    }
    return secureUrl;
  }
}
