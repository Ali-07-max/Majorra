import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:Majorra/models/cart_model.dart';
import 'package:Majorra/models/product_model.dart';
import 'package:Majorra/providers/cart_provider.dart';
import 'package:Majorra/services/product_service.dart';
import 'package:provider/provider.dart';

class ProductDetailScreen extends StatefulWidget {
  final String productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late Future<Product?> _productFuture;
  final ProductService _productService = ProductService();

  @override
  void initState() {
    super.initState();
    _productFuture = _loadProduct();
  }

  Future<Product?> _loadProduct() async {
    try {
      return await _productService.getProductById(widget.productId);
    } catch (e) {
      debugPrint('Error loading product: ${e.toString()}');
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Product?>(
      future: _productFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingScreen();
        }
        if (!snapshot.hasData || snapshot.data == null) {
          return _buildErrorScreen();
        }
        final product = snapshot.data!;
        return _buildProductScreen(product);
      },
    );
  }

  Widget _buildLoadingScreen() {
    return Scaffold(
      body: Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(
            Theme.of(context).primaryColor,
          ),
        ),
      ),
    );
  }

  Widget _buildErrorScreen() {
    return Scaffold(
      appBar: AppBar(title: const Text('Product Not Found')),
      body: const Center(
        child: Text('This product is no longer available'),
      ),
    );
  }

  Widget _buildProductScreen(Product product) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            flexibleSpace: _buildMainImage(product),
            collapsedHeight: 80,
            backgroundColor: Colors.transparent,
            pinned: true,
          ),
          if (product.galleryBase64.isNotEmpty)
            SliverToBoxAdapter(
              child: _buildGallerySection(product),
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPriceTag(context, product),
                  const SizedBox(height: 24),
                  _buildProductMeta(),
                  const SizedBox(height: 32),
                  _buildDescriptionSection(context, product),
                  const SizedBox(height: 32),
                  if (product.specifications != null && product.specifications!.isNotEmpty)
                    _buildSpecificationsSection(product),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: _buildAddToCartButton(context,product),
    );
  }

  Widget _buildMainImage(Product product) {
    return Stack(
      children: [
        Positioned.fill(
          child: Image.memory(
            base64Decode(product.imageBase64),
            fit: BoxFit.cover,
            errorBuilder: (ctx, error, stack) => Container(
              color: Colors.grey[200],
              child: const Center(child: Icon(Icons.image_not_supported)),
            ),
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.6),
                  Colors.transparent,
                  Colors.black.withOpacity(0.3),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

Widget _buildGallerySection(Product product) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'More Images',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 200, // Fixed height for horizontal scroll view
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            shrinkWrap: true,
            physics: const BouncingScrollPhysics(),
            itemCount: product.galleryBase64.length,
            separatorBuilder: (context, index) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              return Container(
                width: 300, // Fixed width for each image item
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.memory(
                    base64Decode(product.galleryBase64[index]),
                    fit: BoxFit.cover,
                    errorBuilder: (ctx, error, stack) => Container(
                      color: Colors.grey[100],
                      child: const Center(child: Icon(Icons.broken_image)),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    ),
  );
}
  Widget _buildPriceTag(BuildContext context, Product product) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withOpacity(0.9),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '\$${product.price.toStringAsFixed(2)}',
        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildProductMeta() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildMetaItem(Icons.star, '4.8', 'Rating'),
        _buildMetaItem(Icons.inventory_2, 'In Stock', 'Availability'),
        _buildMetaItem(Icons.local_offer, '20% Off', 'Discount'),
      ],
    );
  }

  Widget _buildMetaItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, size: 28, color: Colors.grey[600]),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600
        )),
        Text(label, style: TextStyle(
          fontSize: 12,
          color: Colors.grey[600]
        )),
      ],
    );
  }

  Widget _buildDescriptionSection(BuildContext context, Product product) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Product Details', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            Text(product.description, style: TextStyle(
              fontSize: 15,
              height: 1.5,
              color: Colors.grey[700]
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildSpecificationsSection(Product product) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Specifications', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            ...product.specifications!.entries.map((e) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(e.key, style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500
                    )),
                  ),
                  Expanded(
                    child: Text(e.value, style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600
                    )),
                  ),
                ],
              ),
            )).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildAddToCartButton(BuildContext context, Product product) {
    return FloatingActionButton.extended(
      icon: const Icon(Icons.shopping_bag_outlined),
      label: const Text('Add to Cart'),
      backgroundColor: Theme.of(context).primaryColor,
      onPressed: () {

        context.read<CartProvider>().addToCart(CartItem(
  id: Random().nextInt(1000000).toString(),
  productId: widget.productId,
  name: product.name,
  price: product.price,
  imageBase64: product.imageBase64,
));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Product added to cart'),
            duration: const Duration(seconds: 2),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () {
                context.read<CartProvider>().removeFromCart(product.id);
              },
            ),
          ),
        );
      },
    );
  }
}