import 'dart:math';

import 'package:flutter/material.dart';
import 'package:Majorra/models/cart_model.dart';
import 'package:Majorra/models/product_model.dart';
import 'package:Majorra/providers/cart_provider.dart';
import 'package:Majorra/providers/product_provider.dart';
import 'package:Majorra/providers/wish_list_provider.dart';
import 'package:Majorra/utils/app_theme.dart';
import 'package:Majorra/views/product/product_details_view.dart';
import 'package:Majorra/widgets/product_card.dart';
import 'package:provider/provider.dart';

class CategoryProductsScreen extends StatefulWidget {
  final String category;

  const CategoryProductsScreen({super.key, required this.category});

  @override
  State<CategoryProductsScreen> createState() => _CategoryProductsScreenState();
}

class _CategoryProductsScreenState extends State<CategoryProductsScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadProducts());
  }

  Future<void> _loadProducts() async {
    final provider = Provider.of<ProductProvider>(context, listen: false);
    await provider.loadProductsByCategory(widget.category);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: _buildProductGrid(),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      title: Text(
        widget.category,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
      ),
      centerTitle: true,
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primary, AppColors.primary],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
    );
  }

  Widget _buildProductGrid() {
    return Consumer<ProductProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(strokeWidth: 2.5),
          );
        }

        if (provider.categoryProducts.isEmpty) {
          return _buildEmptyState();
        }

        return RefreshIndicator(
          onRefresh: _loadProducts,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GridView.builder(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 300,
                childAspectRatio: 0.68,
                mainAxisSpacing: 20,
                crossAxisSpacing: 20,
                mainAxisExtent: 280,
              ),
              itemCount: provider.categoryProducts.length,
              itemBuilder: (context, index) {
                final product = provider.categoryProducts[index];
                return ProductCard(
                  product: product,
                  onAddToCart: () => _handleAddToCart(product),
                  onToggleFavorite: () => _toggleFavorite(product.id,product),
                  nav: () => _navigateToProductDetail(product.id),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 20),
          Text(
            'No Products Found',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'We couldn\'t find any ${widget.category.toLowerCase()} products',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToProductDetail(String productId) {
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (context, animation, secondaryAnimation) =>
            ProductDetailScreen(productId: productId),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
      ),
    );
  }

  void _handleAddToCart(Product product) {
   context.read<CartProvider>().addToCart(CartItem(
  id: Random().nextInt(1000000).toString(),
  productId: product.id,
  name: product.name,
  price: product.price,
  imageBase64: product.imageBase64,
));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name} added to cart'),
        duration: const Duration(seconds: 2),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            context.read<CartProvider>().removeFromCart(product.id);
          },
        ),
      ),
    );
  }

void _toggleFavorite(String productId, Product product) {
  final wishlistProvider = context.read<WishlistProvider>();
  final isInWishlist = wishlistProvider.isInWishlist(productId);
  
  if (isInWishlist) {
    wishlistProvider.removeFromWishlist(productId);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Removed ${product.name} from wishlist')),
    );
  } else {
    wishlistProvider.addToWishlist(product);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Added ${product.name} to wishlist')),
    );
  }
}

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}