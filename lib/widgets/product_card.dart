import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:Majorra/providers/wish_list_provider.dart';
import 'package:provider/provider.dart';
import '../models/product_model.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onAddToCart;
  final VoidCallback onToggleFavorite;
  final bool isFavorite;
  final VoidCallback nav;

  const ProductCard({
    super.key,
    required this.product,
    required this.nav,
    required this.onAddToCart,
    required this.onToggleFavorite,
    this.isFavorite = false,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = constraints.maxWidth;
        final contentHeight = cardWidth * 0.4; // 40% of card width

        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Image Section (60% of card)
              Flexible(
                flex: 6,
                child: InkWell(
                  onTap: nav,
                  child: _buildImageSection(context, cardWidth)),),
              // Content Section (40% of card with strict constraints)
              ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: contentHeight,
                  maxHeight: contentHeight,
                ),
                child: Padding(
                  padding: EdgeInsets.all(cardWidth * 0.04),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Product Name with scrollable overflow
                      SizedBox(
                        height: contentHeight * 0.4,
                        child: SingleChildScrollView(
                          physics: const ClampingScrollPhysics(),
                          child: Text(
                            product.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: cardWidth * 0.06,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      // Spacer between name and price/cart
                      const Spacer(),
                      // Price and Cart Row
                      SizedBox(
                        height: contentHeight * 0.4,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                '\$${product.price.toStringAsFixed(2)}',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: cardWidth * 0.07,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue.shade800,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.add_shopping_cart,
                                size: cardWidth * 0.08,
                                color: Colors.blue.shade800,
                              ),
                              onPressed: product.inStock ? onAddToCart : null,
                            ),
                             
                          ],
                        ),
                      ),
                    
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

Widget _buildImageSection(BuildContext context, double cardWidth) {
  return Stack(
    children: [
      ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
        child: Image.memory(
          base64Decode(product.imageBase64),
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          errorBuilder: (ctx, error, stack) => Center(
            child: Icon(
              Icons.image_not_supported,
              size: cardWidth * 0.3,
              color: Colors.grey.shade400,
            ),
          ),
        ),
      ),
      Positioned(
        top: 4,
        right: 4,
        child: IconButton(
          icon: Icon(
            context.watch<WishlistProvider>().isInWishlist(product.id)
                ? Icons.favorite
                : Icons.favorite_border,
            color: Colors.red,
          ),
          onPressed: onToggleFavorite,
        ),
      ),
      if (!product.inStock)
        Positioned.fill(
          child: Container(
            color: Colors.black54,
            alignment: Alignment.center,
            child: RotatedBox(
              quarterTurns: 1,
              child: Text(
                'SOLD OUT',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: cardWidth * 0.07,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
            ),
          ),
        ),
    ],
  );
}
}