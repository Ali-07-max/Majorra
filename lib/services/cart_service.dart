import 'dart:convert';

import 'package:Majorra/models/cart_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CartService {
  static const _cartKey = 'user_cart';

  Future<void> saveCart(List<CartItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = items.map((item) => item.toJson()).toList();
    await prefs.setStringList(_cartKey, jsonList.map((e) => jsonEncode(e)).toList());
  }

  Future<List<CartItem>> loadCart() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(_cartKey) ?? [];
    return jsonList.map((e) => CartItem.fromJson(jsonDecode(e))).toList();
  }

  Future<void> clearCart() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cartKey);
  }
}