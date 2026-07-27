import 'package:flutter/material.dart';
import 'package:Majorra/models/cart_model.dart';
import 'package:Majorra/services/cart_service.dart';


class CartProvider extends ChangeNotifier {
  final CartService _cartService = CartService();
  List<CartItem> _items = [];

  List<CartItem> get items => _items;
  double get totalPrice => _items.fold(0, (sum, item) => sum + item.totalPrice);

  CartProvider() {
    loadCart();
  }

  Future<void> loadCart() async {
    _items = await _cartService.loadCart();
    notifyListeners();
  }

  Future<void> _saveCart() async {
    await _cartService.saveCart(_items);
  }

  void addToCart(CartItem newItem) {
    final index = _items.indexWhere((item) => item.productId == newItem.productId);
    if (index >= 0) {
      _items[index].quantity++;
    } else {
      _items.add(newItem);
    }
    notifyListeners();
    _saveCart();
  }

  void removeFromCart(String productId) {
    _items.removeWhere((item) => item.productId == productId);
    notifyListeners();
    _saveCart();
  }

  void updateQuantity(String productId, int newQuantity) {
    final index = _items.indexWhere((item) => item.productId == productId);
    if (index >= 0) {
      _items[index].quantity = newQuantity.clamp(1, 999);
      notifyListeners();
      _saveCart();
    }
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
    _saveCart();
  }
}