import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  final FirebaseDatabase _database = FirebaseDatabase.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  late DatabaseReference _ordersRef;

  @override
  void initState() {
    super.initState();
    _ordersRef = _database.ref('orders');
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;
    if (user == null) {
      return _buildNotLoggedIn();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order History'),
        centerTitle: true,
      ),
      body: StreamBuilder<DatabaseEvent>(
  stream: _ordersRef.orderByChild('userId').equalTo(user.uid).onValue,
  builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Center(child: CircularProgressIndicator());
    }

    if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
      return _buildEmptyState();
    }

    // Corrected data parsing
    final ordersMap = Map<dynamic, dynamic>.from(
        snapshot.data!.snapshot.value as Map<dynamic, dynamic>);
        
    final orders = ordersMap.entries.map((e) {
      final data = Map<String, dynamic>.from(e.value as Map<dynamic, dynamic>);
      
      return Order(
        id: e.key.toString(), // Convert key to string explicitly
        userId: data['userId']?.toString() ?? '',
        total: (data['total'] as num?)?.toDouble() ?? 0.0,
        status: data['status']?.toString() ?? 'pending',
        timestamp: (data['timestamp'] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch,
        items: (data['items'] as List<dynamic>? ?? [])
            .map((item) => OrderItem.fromJson(Map<String, dynamic>.from(item as Map)))
            .toList(),
        address: Address.fromJson(
          Map<String, dynamic>.from(data['address'] as Map)),
      );
    }).toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      itemBuilder: (context, index) => _buildOrderCard(orders[index]),
    );
  },
),
    );
  }

  Widget _buildOrderCard(Order order) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        leading: _buildStatusIndicator(order.status),
        title: Text('Order #${order.id.substring(0, 8)}'),
        subtitle: Text(
          DateFormat('MMM dd, yyyy - hh:mm a').format(
              DateTime.fromMillisecondsSinceEpoch(order.timestamp)),
          style: TextStyle(color: Colors.grey[600]),
        ),
        trailing: Text('\$${order.total.toStringAsFixed(2)}',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionTitle('Items'),
                ...order.items.map((item) => _buildOrderItem(item)).toList(),
                const SizedBox(height: 16),
                _buildSectionTitle('Shipping Address'),
                _buildAddressInfo(order.address),
                const SizedBox(height: 16),
                _buildSectionTitle('Order Status'),
                _buildStatusDetail(order.status),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusIndicator(String status) {
    Color color;
    switch (status.toLowerCase()) {
      case 'delivered':
        color = Colors.green;
        break;
      case 'cancelled':
        color = Colors.red;
        break;
      case 'shipped':
        color = Colors.orange;
        break;
      default:
        color = Colors.grey;
    }
    
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _buildOrderItem(OrderItem item) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.memory(
              base64Decode(item.imageBase64),
              width: 50,
              height: 50,
              fit: BoxFit.cover,
              errorBuilder: (ctx, error, stack) => const Icon(Icons.image),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name,
                    style: const TextStyle(fontWeight: FontWeight.w500)),
                Text('Qty: ${item.quantity}',
                    style: TextStyle(color: Colors.grey[600])),
              ],
            ),
          ),
          Text('\$${(item.price * item.quantity).toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildAddressInfo(Address address) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${address.street}, ${address.city}'),
        Text('${address.state}, ${address.zipCode}'),
        Text('Phone: ${address.phone}'),
      ],
    );
  }

  Widget _buildStatusDetail(String status) {
    return Chip(
      label: Text(status.toUpperCase()),
      backgroundColor: _getStatusColor(status).withOpacity(0.1),
      labelStyle: TextStyle(
        color: _getStatusColor(status),
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'shipped':
        return Colors.blue;
      case 'delivered':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 20),
          const Text(
            'No Orders Found',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Text(
            'Your completed orders will appear here',
            style: TextStyle(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildNotLoggedIn() {
    return Scaffold(
      appBar: AppBar(title: const Text('Order History')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 60, color: Colors.red),
            const SizedBox(height: 20),
            const Text(
              'Authentication Required',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            const Text('Please login to view your order history'),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              icon: const Icon(Icons.login),
              label: const Text('Sign In'),
              onPressed: () => context.push('/login'),
            ),
          ],
        ),
      ),
    );
  }
}

// Data Models
class Order {
  final String id;
  final String userId;
  final double total;
  final String status;
  final int timestamp;
  final List<OrderItem> items;
  final Address address;

  Order({
    required this.id,
    required this.userId,
    required this.total,
    required this.status,
    required this.timestamp,
    required this.items,
    required this.address,
  });
}

class OrderItem {
  final String productId;
  final String name;
  final double price;
  final int quantity;
  final String imageBase64;

  OrderItem({
    required this.productId,
    required this.name,
    required this.price,
    required this.quantity,
    required this.imageBase64,
  });

factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
  productId: json['productId']?.toString() ?? '',
  name: json['name']?.toString() ?? '',
  price: (json['price'] as num?)?.toDouble() ?? 0.0,
  quantity: (json['quantity'] as num?)?.toInt() ?? 1,
  imageBase64: json['imageBase64']?.toString() ?? '',
);
}

class Address {
  final String street;
  final String city;
  final String state;
  final String zipCode;
  final String phone;

  Address({
    required this.street,
    required this.city,
    required this.state,
    required this.zipCode,
    required this.phone,
  });

 factory Address.fromJson(Map<String, dynamic> json) => Address(
  street: json['street']?.toString() ?? '',
  city: json['city']?.toString() ?? '',
  state: json['state']?.toString() ?? '',
  zipCode: json['zip']?.toString() ?? '',
  phone: json['phone']?.toString() ?? '',
);
}