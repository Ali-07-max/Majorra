import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:Majorra/models/cart_model.dart';
import 'package:Majorra/providers/cart_provider.dart';
import 'package:Majorra/views/product/order_confirm_screen.dart';
import 'package:provider/provider.dart';


class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping Cart'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => context.read<CartProvider>().clearCart(),
          ),
        ],
      ),
      body: Consumer<CartProvider>(
        builder: (context, provider, _) {
          if (provider.items.isEmpty) {
            return const Center(child: Text('Your cart is empty'));
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: provider.items.length,
                  itemBuilder: (context, index) {
                    final item = provider.items[index];
                    return _buildCartItem(context, item);
                  },
                ),
              ),
              _buildTotalSection(context),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _placeOrder(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                    ),
                    child: const Text('Place Order', style: TextStyle(color: Colors.white)),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCartItem(BuildContext context, CartItem item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Image.memory(
              base64Decode(item.imageBase64),
              width: 80,
              height: 80,
              fit: BoxFit.cover,
              errorBuilder: (ctx, error, stack) => const Icon(Icons.error),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name, style: Theme.of(context).textTheme.titleSmall),
                  Text('\$${item.price.toStringAsFixed(2)}',
                    style: TextStyle(color: Colors.grey.shade600)),
                ],
              ),
            ),
            _buildQuantityControls(context, item),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => context.read<CartProvider>().removeFromCart(item.productId),
            ),
          ],
        ),
      ),
    );
  }
void _placeOrder(BuildContext context) async {
  final provider = context.read<CartProvider>();
  if (provider.items.isEmpty) return;

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Confirm Order'),
      content: Text('Total: \$${provider.totalPrice.toStringAsFixed(2)}'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => OrderConfirmationScreen(
      totalPrice: context.read<CartProvider>().totalPrice,
      cartItems: context.read<CartProvider>().items,
    ),
  ),
),
          child: const Text('Add Address Details'),
        ),
      ],
    ),
  );

  if (confirmed == true) {
    provider.clearCart();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Order placed successfully!')),
    );
  }
}
  Widget _buildQuantityControls(BuildContext context, CartItem item) {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.remove),
          onPressed: () => context.read<CartProvider>().updateQuantity(
            item.productId,
            item.quantity - 1,
          ),
        ),
        Text(item.quantity.toString()),
        IconButton(
          icon: const Icon(Icons.add),
          onPressed: () => context.read<CartProvider>().updateQuantity(
            item.productId,
            item.quantity + 1,
          ),
        ),
      ],
    );
  }

  Widget _buildTotalSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('Total:', style: Theme.of(context).textTheme.titleLarge),
          Text(
            '\$${context.watch<CartProvider>().totalPrice.toStringAsFixed(2)}',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Theme.of(context).primaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}