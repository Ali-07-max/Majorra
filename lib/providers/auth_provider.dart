import 'package:email_auth/email_auth.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase;
import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  
  bool _isLoading = false;
  User? _user;
  String? _error;  // Getters
  bool get isLoading => _isLoading;
  User? get user => _user;
  String? get error => _error;
  bool get isAuthenticated => _user != null;
  final EmailAuth _emailAuth = EmailAuth(
    sessionName: "Majorra OTP Session",
  );
  final firebase.FirebaseAuth _auth = firebase.FirebaseAuth.instance;
  // Constructor - check if user is already logged in
  AuthProvider() {
    _checkCurrentUser();
  }

  // Check if user is already logged in
  Future<void> _checkCurrentUser() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      _user = (await _authService.getCurrentUser());
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
Future<bool> register(String name, String email, String password) async {
  try {
    _isLoading = true;
    notifyListeners();

    // Create user
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    // Update user display name
    await credential.user!.updateDisplayName(name);
    
    // Send verification email
    await credential.user!.sendEmailVerification();
    
    return true;
  } catch (e) {
    _error = e.toString();
    return false;
  } finally {
    _isLoading = false;
    notifyListeners();
  }
}
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      _user = (await _authService.login(email, password)) as User?;
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
Future<void> sendOtpCode(String email) async {
    final bool result = await _emailAuth.sendOtp(
      recipientMail: email,
      // length defaults to 6
      otpLength: 6,
    );
    if (!result) {
      throw Exception("Unable to send OTP. Check your configuration.");
    }
  }
   Future<bool> verifyOtpCode(String email, String userOtp) async {
    return _emailAuth.validateOtp(
      recipientMail: email,
      userOtp: userOtp,
    );
  }
  // Register
  // Future<bool> register(String name, String email, String password) async {
  //   _isLoading = true;
  //   _error = null;
  //   notifyListeners();
    
  //   try {
  //     _user = (await _authService.register(name, email, password)) as User?;
  //     return true;
  //   } catch (e) {
  //     _error = e.toString();
  //     return false;
  //   } finally {
  //     _isLoading = false;
  //     notifyListeners();
  //   }
  // }
 
  // Logout
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      await _authService.logout();
      _user = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Forgot password
  Future<bool> forgotPassword(String email) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      await _authService.forgotPassword(email);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update profile
  Future<bool> updateProfile(Map<String, dynamic> data) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      _user = await _authService.updateProfile(data);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Change password
  Future<bool> changePassword(String currentPassword, String newPassword) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      await _authService.changePassword(currentPassword, newPassword);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}