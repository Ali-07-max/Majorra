// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../models/cart_model.dart';
// import '../providers/cart_provider.dart';
// import '../utils/app_theme.dart';

// class CartItemCard extends StatelessWidget {
//   final CartItem cartItem;

//   const CartItemCard({
//     Key? key,
//     required this.cartItem,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     final cartProvider = Provider.of<CartProvider>(context);
//     final product = cartItem.product;
//     final quantity = cartItem.quantity;
    
//     return Card(
//       margin: const EdgeInsets.only(bottom: 16),
//       child: Padding(
//         padding: const EdgeInsets.all(12),
//         child: Row(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Product Image
//             ClipRRect(
//               borderRadius: BorderRadius.circular(8),
//               child:Image.memory(product.imageBytes,
//                   width: 100,
//                 height: 100,
//  fit: BoxFit.cover,
//                 errorBuilder: (context, error, stackTrace) {
//                   return Container(
//                     width: 100,
//                     height: 100,
//                     color: Colors.grey[200],
//                     child: const Icon(
//                       Icons.image_not_supported,
//                       color: Colors.grey,
//                     ),
//                   );
//                 },
//               )
              
              
             
//             ),
            
//             const SizedBox(width: 16),
            
//             // Product Details
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // Product Name
//                   Text(
//                     product.name,
//                     style: const TextStyle(
//                       fontWeight: FontWeight.bold,
//                       fontSize: 16,
//                     ),
//                     maxLines: 2,
//                     overflow: TextOverflow.ellipsis,
//                   ),
                  
//                   const SizedBox(height: 4),
                  
//                   // Price
//                   if (product.discountPrice != null) ...[
//                     Row(
//                       children: [
//                         Text(
//                           '\$${product.discountPrice!.toStringAsFixed(2)}',
//                           style: const TextStyle(
//                             fontWeight: FontWeight.bold,
//                             color: AppColors.primary,
//                           ),
//                         ),
//                         const SizedBox(width: 4),
//                         Text(
//                           '\$${product.price.toStringAsFixed(2)}',
//                           style: const TextStyle(
//                             decoration: TextDecoration.lineThrough,
//                             color: AppColors.textSecondary,
//                             fontSize: 12,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ] else ...[
//                     Text(
//                       '\$${product.price.toStringAsFixed(2)}',
//                       style: const TextStyle(
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ],
                  
//                   const SizedBox(height: 12),
                  
//                   // Quantity Controls
//                   Row(
//                     children: [
//                       // Decrease Quantity
//                       _buildQuantityButton(
//                         context,
//                         icon: Icons.remove,
//                         onPressed: () {
//                           if (quantity > 1) {
//                             cartProvider.updateQuantity(product, quantity - 1);
//                           } else {
//                             _showRemoveItemDialog(context, product.id as int);
//                           }
//                         },
//                       ),
                      
//                       // Quantity
//                       Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 8),
//                         child: Text(
//                           quantity.toString(),
//                           style: const TextStyle(
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
                      
//                       // Increase Quantity
//                       _buildQuantityButton(
//                         context,
//                         icon: Icons.add,
//                         onPressed: () {
//                           cartProvider.updateQuantity(product, quantity + 1);
//                         },
//                       ),
                      
//                       const Spacer(),
                      
//                       // Total Price
//                       Text(
//                         '\$${cartItem.total.toStringAsFixed(2)}',
//                         style: const TextStyle(
//                           fontWeight: FontWeight.bold,
//                           fontSize: 16,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
            
//             // Remove Button
//             IconButton(
//               icon: const Icon(Icons.delete_outline),
//               color: AppColors.error,
//               onPressed: () => _showRemoveItemDialog(context, product.id as int),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildQuantityButton(
//     BuildContext context, {
//     required IconData icon,
//     required VoidCallback onPressed,
//   }) {
//     return Container(
//       decoration: BoxDecoration(
//         border: Border.all(color: AppColors.divider),
//         borderRadius: BorderRadius.circular(4),
//       ),
//       child: IconButton(
//         icon: Icon(icon, size: 16),
//         padding: const EdgeInsets.all(4),
//         constraints: const BoxConstraints(),
//         onPressed: onPressed,
//       ),
//     );
//   }

//   void _showRemoveItemDialog(BuildContext context, int productId) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Remove Item'),
//         content: const Text(
//           'Are you sure you want to remove this item from your cart?',
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.of(context).pop(),
//             child: const Text('CANCEL'),
//           ),
//           TextButton(
//             onPressed: () {
//               Provider.of<CartProvider>(context, listen: false)
//                   .removeFromCart(productId);
//               Navigator.of(context).pop();
//             },
//             child: const Text(
//               'REMOVE',
//               style: TextStyle(color: AppColors.error),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }