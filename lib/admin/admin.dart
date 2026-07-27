import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:intl/intl.dart';
import 'package:Majorra/views/order/order_history_screen.dart';

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  final FirebaseDatabase _database = FirebaseDatabase.instance;
  late DatabaseReference _ordersRef;
  String _selectedFilter = 'all';
  final List<String> _statusOptions = [
    'all',
    'pending',
    'processing',
    'shipped',
    'delivered',
    'cancelled'
  ];

  @override
  void initState() {
    super.initState();
    _ordersRef = _database.ref('orders');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Management'),
        centerTitle: true,
        actions: [
          _buildStatusFilter(),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() {}),
          ),
        ],
      ),
      body: StreamBuilder<DatabaseEvent>(
        stream: _ordersRef.onValue,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
            return const Center(child: Text('No orders found'));
          }

          final orders = _processOrdersData(snapshot.data!.snapshot);
          
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (context, index) => _buildOrderCard(orders[index]),
          );
        },
      ),
    );
  }

  List<Order> _processOrdersData(DataSnapshot snapshot) {
    final ordersMap = Map<dynamic, dynamic>.from(snapshot.value as Map<dynamic, dynamic>);
    
    return ordersMap.entries.map((e) {
      final data = Map<String, dynamic>.from(e.value as Map<dynamic, dynamic>);
      return Order(
        id: e.key.toString(),
        userId: data['userId']?.toString() ?? '',
        total: (data['total'] as num?)?.toDouble() ?? 0.0,
        status: data['status']?.toString()?.toLowerCase() ?? 'pending',
        timestamp: (data['timestamp'] as num?)?.toInt() ?? 0,
        items: (data['items'] as List<dynamic>? ?? [])
            .map((item) => OrderItem.fromJson(Map<String, dynamic>.from(item as Map<dynamic, dynamic>)))
            .toList(),
        address: Address.fromJson(
          Map<String, dynamic>.from(data['address'] as Map<dynamic, dynamic>)),
      );
    }).toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp))
      ..retainWhere((order) => 
        _selectedFilter == 'all' || order.status == _selectedFilter);
  }

  Widget _buildOrderCard(Order order) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        leading: _buildStatusIndicator(order.status),
        title: Text('Order #${order.id.substring(0, 8)}'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('User: ${order.userId.substring(0, 6)}...'),
            Text(
              DateFormat('MMM dd, yyyy - hh:mm a').format(
                DateTime.fromMillisecondsSinceEpoch(order.timestamp),
              ),
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
        trailing: Text('\$${order.total.toStringAsFixed(2)}',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
       children: [
  Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStatusDropdown(order),
        const SizedBox(height: 16),
        _buildSectionTitle('Order Details'),
        ...order.items.map((item) => _buildOrderItem(item)), // Remove Map cast
        const SizedBox(height: 16),
        _buildSectionTitle('Shipping Address'),
        _buildAddressInfo(order.address),
      ],
    ),
  ),
],
      ),
    );
  }

  Widget _buildStatusDropdown(Order order) {
    return Row(
      children: [
        const Text('Order Status: ', style: TextStyle(fontWeight: FontWeight.w500)),
        const SizedBox(width: 10),
        DropdownButton<String>(
          value: order.status,
          items: _statusOptions
              .where((status) => status != 'all')
              .map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(value.toUpperCase()),
            );
          }).toList(),
          onChanged: (newStatus) => _updateOrderStatus(order.id, newStatus!),
        ),
      ],
    );
  }

  Future<void> _updateOrderStatus(String orderId, String newStatus) async {
    try {
      await _ordersRef.child(orderId).update({'status': newStatus});
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update status: ${e.toString()}')),
      );
    }
  }

  Widget _buildStatusFilter() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: DropdownButton<String>(
        value: _selectedFilter,
        icon: const Icon(Icons.filter_alt),
        items: _statusOptions.map((String value) {
          return DropdownMenuItem<String>(
            value: value,
            child: Text(value.toUpperCase()),
          );
        }).toList(),
        onChanged: (value) => setState(() => _selectedFilter = value!),
      ),
    );
  }

  Widget _buildStatusIndicator(String status) {
    final color = _getStatusColor(status);
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'processing':
        return Colors.blue;
      case 'shipped':
        return Colors.purple;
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
Widget _buildOrderItem(OrderItem orderItem) {
  return ListTile(
    leading: ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.memory(
        base64Decode(orderItem.imageBase64),
        width: 50,
        height: 50,
        fit: BoxFit.cover,
      ),
    ),
    title: Text(orderItem.name),
    subtitle: Text('Qty: ${orderItem.quantity}'),
    trailing: Text('\$${(orderItem.price * orderItem.quantity).toStringAsFixed(2)}'),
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
}

// Reuse Order, OrderItem, and Address models from previous implementation