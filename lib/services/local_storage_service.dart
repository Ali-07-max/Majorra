import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class LocalStorageService {
  static const String USER_KEY = 'user_data';
  
  // Save user data
  Future<void> saveUser(User user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userData = json.encode(user.toFirestore());
      await prefs.setString('$USER_KEY:${user.id}', userData);
      await prefs.setString(USER_KEY, user.id); // Save current user ID
    } catch (e) {
      // Ignore errors in local storage
    }
  }
  
  // Get user data
  Future<User?> getUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString(USER_KEY);
      
      if (userId == null) {
        return null;
      }
      
      final userData = prefs.getString('$USER_KEY:$userId');
      
      if (userData == null) {
        return null;
      }
      
      final data = json.decode(userData) as Map<String, dynamic>;
      return User.fromFirestore(data, userId);
    } catch (e) {
      return null;
    }
  }
  
  // Remove user data
  Future<void> removeUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString(USER_KEY);
      
      if (userId != null) {
        await prefs.remove('$USER_KEY:$userId');
      }
      
      await prefs.remove(USER_KEY);
    } catch (e) {
      // Ignore errors in local storage
    }
  }
}