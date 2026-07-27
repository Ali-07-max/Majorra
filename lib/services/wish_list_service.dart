import 'dart:convert';

import 'package:Majorra/models/product_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WishlistService {
  static const _wishlistKey = 'user_wishlist';

  Future<void> saveWishlist(List<Product> items) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = items.map((item) => item.toJson()).toList();
    await prefs.setStringList(_wishlistKey, jsonList.map((e) => jsonEncode(e)).toList());
  }

  Future<List<Product>> loadWishlist() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(_wishlistKey) ?? [];
    return jsonList.map((e) => Product.fromJson(jsonDecode(e))).toList();
  }
}