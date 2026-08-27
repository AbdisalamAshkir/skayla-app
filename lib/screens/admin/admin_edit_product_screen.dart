import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'package:file_picker/file_picker.dart';
import 'package:google_fonts/google_fonts.dart';

class AdminEditProductScreen extends StatefulWidget {
  final String productId;
  const AdminEditProductScreen({super.key, required this.productId});

  @override
  State<AdminEditProductScreen> createState() => _AdminEditProductScreenState();
}

class _AdminEditProductScreenState extends State<AdminEditProductScreen> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  String _selectedCategory = 'home-decor';
  final List<String> _categories = ['home-decor', 'silicone', 'resin', 'paints'];
  Uint8List? _newImageBytes;
  String? _newFileName;
  String? _existingImageUrl;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadProduct();
  }

  Future<void> _loadProduct() async {
    final doc = await FirebaseFirestore.instance.collection('products').doc(widget.productId).get();
    if (doc.exists) {
      final data = doc.data()!;
      setState(() {
        _nameController.text = data['name'] ?? '';
        final priceVal = data['price'];
        if (priceVal is String) {
          _priceController.text = priceVal;
        } else if (priceVal is num) {
          _priceController.text = priceVal.toString();
        } else {
          _priceController.text = '0';
        }
        _existingImageUrl = data['image'];
        if (data['category'] != null && _categories.contains(data['category'])) {
          _selectedCategory = data['category'];
        }
      });
    }
  }

  Future<void> _pickImage() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image, withData: true);
    if (result != null && result.files.single.bytes != null) {
      setState(() {
        _newImageBytes = result.files.single.bytes;
        _newFileName = result.files.single.name;
      });
    }
  }

  Future<String?> _uploadToCloudinary(Uint8List bytes) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('https://api.cloudinary.com/v1_1/dcsqf8dst/image/upload'),
      );

      request.fields['upload_preset'] = 'skayla-web';
      request.fields['cloud_name'] = 'dcsqf8dst';

      request.files.add(http.MultipartFile.fromBytes(
        'file',
        bytes,
        filename: _newFileName ?? 'product_image.jpg',
      ));

      final response = await request.send();
      if (response.statusCode == 200) {
        final resData = await response.stream.bytesToString();
        final json = jsonDecode(resData);
        return json['secure_url'];
      } else {
        debugPrint('Cloudinary Upload Failed: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      debugPrint('Cloudinary Upload Error: $e');
      return null;
    }
  }

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    final priceStr = _priceController.text.trim();
    if (name.isEmpty || priceStr.isEmpty) return;

    final price = double.tryParse(priceStr);
    if (price == null) return;

    setState(() => _isLoading = true);

    try {
      String? imageUrl = _existingImageUrl;
      if (_newImageBytes != null) {
        imageUrl = await _uploadToCloudinary(_newImageBytes!);
      }

      await FirebaseFirestore.instance.collection('products').doc(widget.productId).update({
        'name': name,
        'price': price,
        'category': _selectedCategory,
        'image': imageUrl,
      });

      if (mounted) Navigator.pop(context);
    } catch (e) {
      debugPrint('Error: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: Text('Edit Product', style: GoogleFonts.inter(fontWeight: FontWeight.bold))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                width: 150, height: 150,
                decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.grey.shade200)),
                child: _newImageBytes != null
                    ? ClipRRect(borderRadius: BorderRadius.circular(20), child: Image.memory(_newImageBytes!, fit: BoxFit.cover))
                    : _existingImageUrl != null
                        ? ClipRRect(borderRadius: BorderRadius.circular(20), child: Image.network(_existingImageUrl!, fit: BoxFit.cover))
                        : const Icon(Icons.add_a_photo_outlined, size: 40, color: Colors.grey),
              ),
            ),
            const SizedBox(height: 32),
            TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Product Name')),
            const SizedBox(height: 16),
            TextField(controller: _priceController, decoration: const InputDecoration(labelText: 'Price', prefixText: '\$ '), keyboardType: TextInputType.number),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              decoration: const InputDecoration(labelText: 'Category'),
              items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (val) => setState(() => _selectedCategory = val!),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity, height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B4D3E), foregroundColor: Colors.white),
                child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text('Update Product'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
