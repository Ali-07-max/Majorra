import 'package:flutter/material.dart';
import 'package:Majorra/models/product_model.dart';
import 'package:Majorra/services/wish_list_service.dart';

class WishlistProvider extends ChangeNotifier {
  final WishlistService _service = WishlistService();
  List<Product> _items = [];

  List<Product> get items => _items;

  WishlistProvider() {
    loadWishlist();
  }

  Future<void> loadWishlist() async {
    _items = await _service.loadWishlist();
    notifyListeners();
  }

  Future<void> _saveWishlist() async {
    await _service.saveWishlist(_items);
  }

  void addToWishlist(Product product) {
    if (!_items.any((item) => item.id == product.id)) {
      _items.add(product);
      notifyListeners();
      _saveWishlist();
    }
  }

  void removeFromWishlist(String productId) {
    _items.removeWhere((item) => item.id == productId);
    notifyListeners();
    _saveWishlist();
  }

  void clearWishlist() {
    _items.clear();
    notifyListeners();
    _saveWishlist();
  }

  bool isInWishlist(String productId) {
    return _items.any((item) => item.id == productId);
  }
}