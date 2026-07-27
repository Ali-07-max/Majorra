import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:Majorra/models/product_model.dart';
import 'dart:convert';

import 'package:Majorra/utils/image_util.dart';

class AddProductScreen extends StatefulWidget {
  @override
  _AddProductScreenState createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();
  String? _mainImageBase64;
  List<String> _galleryImages = [];
  final List<String> _sizes = [];
  final List<String> _colors = [];
  final List<MapEntry<String, String>> _specifications = [];
  final _sizeController = TextEditingController();
  final _colorController = TextEditingController();
  final _specKeyController = TextEditingController();
  final _specValueController = TextEditingController();

  // Controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _discountPriceController = TextEditingController();
  String _selectedCategory = 'Edible Salt';
  bool _inStock = true;
  bool _isLoading = false;
  final List<String> _categories = [
     'Edible Salt',
    'Decor Salt',
    'Home & Kitchen',
    'Arts & Gift',
  ];
//
 Future<void> _pickImage() async {
    setState(() => _isLoading = true);
    try {
      final image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        final base64 = await ImageUtils.compressAndConvertToBase64(image);
        setState(() => _mainImageBase64 = base64);
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Image error: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _pickGalleryImages() async {
    setState(() => _isLoading = true);
    try {
      final images = await _picker.pickMultiImage();
      if (images != null) {
        for (var image in images) {
          final base64 = await ImageUtils.compressAndConvertToBase64(image);
          if (base64 != null) {
            setState(() => _galleryImages.add(base64));
          }
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gallery error: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _addSize() {
    if (_sizeController.text.isNotEmpty) {
      setState(() => _sizes.add(_sizeController.text));
      _sizeController.clear();
    }
  }

  void _addColor() {
    if (_colorController.text.isNotEmpty) {
      setState(() => _colors.add(_colorController.text));
      _colorController.clear();
    }
  }

  void _addSpecification() {
    if (_specKeyController.text.isNotEmpty && _specValueController.text.isNotEmpty) {
      setState(() => _specifications.add(
          MapEntry(_specKeyController.text, _specValueController.text)));
      _specKeyController.clear();
      _specValueController.clear();
    }
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;
    if (_mainImageBase64 == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Please select a main product image')));
      return;
    }
   setState(() => _isLoading = true);
    final newProduct = Product(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text,
      description: _descriptionController.text,
      price: double.parse(_priceController.text),
      discountPrice: _discountPriceController.text.isNotEmpty
          ? double.parse(_discountPriceController.text)
          : null,
      imageBase64: _mainImageBase64!,
      galleryBase64: _galleryImages,
      category: _selectedCategory,
      rating: 0.0,
      reviewCount: 0,
      inStock: _inStock,
      sizes: _sizes,
      colors: _colors,
      specifications: Map.fromEntries(_specifications),
    );

    try {
      print("Its in try catch");
      await FirebaseFirestore.instance
          .collection('products')
          .doc(newProduct.id)
          .set(newProduct.toJson());
          
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Product added successfully!')));
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving product: ${e.toString()}')));
    }finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add New Product'),
        actions: [IconButton(icon: Icon(Icons.save), onPressed: _saveProduct)],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildBasicInfoSection(),
              _buildPricingSection(),
              _buildCategorySection(),
              _buildInventorySection(),
              _buildSizeInputSection(),
              _buildColorInputSection(),
              _buildSpecificationsSection(),
              _buildImageSection(),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBasicInfoSection() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(labelText: 'Product Name'),
              validator: (value) => value!.isEmpty ? 'Required' : null,
            ),
            TextFormField(
              controller: _descriptionController,
              decoration: InputDecoration(labelText: 'Description'),
              maxLines: 3,
              validator: (value) => value!.isEmpty ? 'Required' : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPricingSection() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextFormField(
              controller: _priceController,
              decoration: InputDecoration(labelText: 'Price'),
              keyboardType: TextInputType.number,
              validator: (value) => value!.isEmpty ? 'Required' : null,
            ),
            TextFormField(
              controller: _discountPriceController,
              decoration: InputDecoration(labelText: 'Discount Price (optional)'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorySection() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: DropdownButtonFormField<String>(
          value: _selectedCategory,
          items: _categories.map((category) {
            return DropdownMenuItem(
              value: category,
              child: Text(category),
            );
          }).toList(),
          onChanged: (value) => setState(() => _selectedCategory = value!),
          decoration: InputDecoration(labelText: 'Category'),
        ),
      ),
    );
  }

  Widget _buildInventorySection() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: SwitchListTile(
          title: Text('In Stock'),
          value: _inStock,
          onChanged: (value) => setState(() => _inStock = value),
        ),
      ),
    );
  }

  Widget _buildSizeInputSection() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Sizes', style: TextStyle(fontWeight: FontWeight.bold)),
            Wrap(
              spacing: 8,
              children: _sizes
                  .map((size) => Chip(
                        label: Text(size),
                        onDeleted: () =>
                            setState(() => _sizes.remove(size)),
                      ))
                  .toList(),
            ),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _sizeController,
                    decoration: InputDecoration(labelText: 'Add Size'),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.add),
                  onPressed: _addSize,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildColorInputSection() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Colors', style: TextStyle(fontWeight: FontWeight.bold)),
            Wrap(
              spacing: 8,
              children: _colors
                  .map((color) => Chip(
                        label: Text(color),
                        onDeleted: () =>
                            setState(() => _colors.remove(color)),
                      ))
                  .toList(),
            ),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _colorController,
                    decoration: InputDecoration(labelText: 'Add Color'),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.add),
                  onPressed: _addColor,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpecificationsSection() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Specifications',
                style: TextStyle(fontWeight: FontWeight.bold)),
            ..._specifications.map((entry) => ListTile(
                  title: Text('${entry.key}: ${entry.value}'),
                  trailing: IconButton(
                    icon: Icon(Icons.remove_circle),
                    onPressed: () => setState(() => _specifications.remove(entry)),
                  ),
                )),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _specKeyController,
                    decoration: InputDecoration(labelText: 'Spec Key'),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _specValueController,
                    decoration: InputDecoration(labelText: 'Spec Value'),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.add),
                  onPressed: _addSpecification,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSection() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Images', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            Text('Main Image'),
            _buildImagePreview(_mainImageBase64, _pickImage),
            SizedBox(height: 20),
            Text('Gallery Images'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ..._galleryImages.map((image) => Stack(
                      children: [
                        _buildImagePreview(image, null),
                        Positioned(
                          right: 0,
                          child: IconButton(
                            icon: Icon(Icons.remove_circle, color: Colors.red),
                            onPressed: () => setState(() => _galleryImages.remove(image)),
                          ),
                        ),
                      ],
                    )),
                _buildImagePickerButton(_pickGalleryImages),
                  if (_isLoading)
          Positioned.fill(
            child: Container(
              color: Colors.black45,
              child: const Center(child: CircularProgressIndicator()),
            ),
          ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePreview(String? imageBase64, Function()? onPressed) {
    return imageBase64 != null
        ? Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              image: DecorationImage(
                image: MemoryImage(base64Decode(imageBase64)),
                fit: BoxFit.cover,
              ),
            ),
          )
        : _buildImagePickerButton(onPressed);
  }

  Widget _buildImagePickerButton(Function()? onPressed) {
    return IconButton(
      iconSize: 50,
      icon: Icon(Icons.add_photo_alternate),
      onPressed: onPressed,
    );
  }
}