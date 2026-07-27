import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:Majorra/models/cart_model.dart';
import 'package:Majorra/providers/cart_provider.dart';
import 'package:Majorra/providers/wish_list_provider.dart';
import 'package:provider/provider.dart';
import 'package:Majorra/models/product_model.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Wishlist'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: () => _clearWishlistDialog(context),
          ),
        ],
      ),
      body: Consumer<WishlistProvider>(
        builder: (context, provider, _) {
          if (provider.items.isEmpty) {
            return _buildEmptyState();
          }
          
          return AnimatedList(
            padding: const EdgeInsets.all(16),
            initialItemCount: provider.items.length,
            itemBuilder: (context, index, animation) {
              final product = provider.items[index];
              return _buildWishlistItem(product, animation, context);
            },
          );
        },
      ),
    );
  }

  Widget _buildWishlistItem(Product product, Animation<double> animation, BuildContext context) {
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(-1, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutQuint,
      )),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),),
        margin: const EdgeInsets.only(bottom: 16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              _buildProductImage(product),
              const SizedBox(width: 16),
              _buildProductInfo(context, product),
              _buildActionButtons(context, product),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductImage(Product product) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 80,
        height: 80,
        color: Colors.grey.shade100,
        child: Image.memory(
          base64Decode(product.imageBase64),
          fit: BoxFit.cover,
          errorBuilder: (ctx, error, stack) => const Icon(Icons.broken_image),
        ),
      ),
    );
  }

  Widget _buildProductInfo(BuildContext context, Product product) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(product.name,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text('\$${product.price.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 16,
              color: Theme.of(context).primaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (product.inStock)
            Row(
              children: [
                Icon(Icons.circle, color: Colors.green.shade400, size: 12),
                const SizedBox(width: 4),
                Text('In Stock',
                  style: TextStyle(
                    color: Colors.green.shade400,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, Product product) {
    return Column(
      children: [
        IconButton(
          icon: Icon(Icons.favorite, color: Colors.red.shade400),
          onPressed: () => _removeItemDialog(context, product),
        ),
        const SizedBox(height: 8),
        ElevatedButton.icon(
          icon: const Icon(Icons.shopping_bag, size: 16),
          label: const Text('Add to Cart'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).primaryColor,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          onPressed: () => _moveToCart(context, product),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.favorite_border, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 20),
          Text('Your Wishlist is Empty',
            style: TextStyle(
              fontSize: 22,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text('Tap the heart icon to save items you love',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  void _removeItemDialog(BuildContext context, Product product) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Item'),
        content: Text('Remove ${product.name} from wishlist?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<WishlistProvider>().removeFromWishlist(product.id);
              Navigator.pop(context);
            },
            child: const Text('Remove', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _clearWishlistDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Wishlist'),
        content: const Text('Remove all items from your wishlist?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<WishlistProvider>().clearWishlist();
              Navigator.pop(context);
            },
            child: const Text('Clear All', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _moveToCart(BuildContext context, Product product) {
    context.read<CartProvider>().addToCart(CartItem(
      id: Random().nextInt(1000000).toString(),
      productId: product.id,
      name: product.name,
      price: product.price,
      imageBase64: product.imageBase64,
    ));
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added ${product.name} to cart'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}