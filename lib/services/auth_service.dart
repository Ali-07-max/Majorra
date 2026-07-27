import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../models/user_model.dart';
import 'firebase_service.dart';
import 'local_storage_service.dart';

class AuthService {
  final FirebaseService _firebaseService = FirebaseService();
  final LocalStorageService _localStorageService = LocalStorageService();

  // Check if user is already authenticated
  Future<bool> isAuthenticated() async {
    return _firebaseService.currentUser != null;
  }

  // Get current user
  Future<User?> getCurrentUser() async {
    // First check if we have a Firebase user
    final firebaseUser = _firebaseService.currentUser;
    
    if (firebaseUser != null) {
      try {
        // Get additional user data from Firestore
        final userDoc = await _firebaseService
            .userDocument(firebaseUser.uid)
            .get();
        
        if (userDoc.exists) {
          final userData = userDoc.data() as Map<String, dynamic>;
          final user = User.fromFirebase(firebaseUser, userData);
          
          // Save user data to local storage
          await _localStorageService.saveUser(user);
          
          return user;
        } else {
          // If user exists in Auth but not in Firestore, create the document
          final user = User.fromFirebase(firebaseUser, null);
          await _firebaseService
              .userDocument(firebaseUser.uid)
              .set(user.toFirestore());
              
          // Save user data to local storage
          await _localStorageService.saveUser(user);
          
          return user;
        }
      } catch (e) {
        // If error occurs, try to get user from local storage
        return await _localStorageService.getUser();
      }
    }
    
    // If no Firebase user, check local storage as fallback
    return await _localStorageService.getUser();
  }

  // Login
  Future<User> login(String email, String password) async {
    try {
      // Sign in with Firebase Auth
      final userCredential = await _firebaseService.auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      if (userCredential.user == null) {
        throw Exception('Failed to sign in');
      }
      
      // Get additional user data from Firestore
      final userDoc = await _firebaseService
          .userDocument(userCredential.user!.uid)
          .get();
      
      Map<String, dynamic>? userData;
      if (userDoc.exists) {
        userData = userDoc.data() as Map<String, dynamic>;
      }
      
      // Create User model
      final user = User.fromFirebase(userCredential.user!, userData);
      
      // Save user to local storage
      await _localStorageService.saveUser(user);
      
      return user;
    } on firebase_auth.FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          throw Exception('No user found with this email');
        case 'wrong-password':
          throw Exception('Wrong password');
        case 'user-disabled':
          throw Exception('This account has been disabled');
        case 'invalid-email':
          throw Exception('Invalid email address');
        default:
          throw Exception('Authentication failed: ${e.message}');
      }
    } catch (e) {
      throw Exception('Authentication failed: $e');
    }
  }

  // Register
  Future<User> register(String name, String email, String password) async {
    try {
      // Create user with Firebase Auth
      final userCredential = await _firebaseService.auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      if (userCredential.user == null) {
        throw Exception('Failed to create account');
      }
      
      // Update display name
      await userCredential.user!.updateDisplayName(name);
      
      // Create User model
      final user = User(
        id: userCredential.user!.uid,
        name: name,
        email: email,
      );
      
      // Save additional user data to Firestore
      await _firebaseService
          .userDocument(userCredential.user!.uid)
          .set(user.toFirestore());
      
      // Save user to local storage
      await _localStorageService.saveUser(user);
      
      return user;
    } on firebase_auth.FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'email-already-in-use':
          throw Exception('This email is already registered');
        case 'invalid-email':
          throw Exception('Invalid email address');
        case 'operation-not-allowed':
          throw Exception('Email/password accounts are not enabled');
        case 'weak-password':
          throw Exception('Password is too weak');
        default:
          throw Exception('Registration failed: ${e.message}');
      }
    } catch (e) {
      throw Exception('Registration failed: $e');
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      // Sign out from Firebase Auth
      await _firebaseService.auth.signOut();
    } catch (e) {
      // If logout API fails, continue with local logout
    } finally {
      // Always clear local data regardless of API result
      await _localStorageService.removeUser();
    }
  }

  // Forgot password
  Future<void> forgotPassword(String email) async {
    try {
      await _firebaseService.auth.sendPasswordResetEmail(email: email);
    } on firebase_auth.FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          throw Exception('No user found with this email');
        case 'invalid-email':
          throw Exception('Invalid email address');
        default:
          throw Exception('Password reset failed: ${e.message}');
      }
    } catch (e) {
      throw Exception('Password reset failed: $e');
    }
  }

  // Update profile
  Future<User> updateProfile(Map<String, dynamic> data) async {
    try {
      final user = _firebaseService.currentUser;
      
      if (user == null) {
        throw Exception('You must be logged in to update your profile');
      }
      
      // Update display name if provided
      if (data.containsKey('name')) {
        await user.updateDisplayName(data['name']);
      }
      
      // Update email if provided
      if (data.containsKey('email')) {
        await user.updateEmail(data['email']);
      }
      
      // Update profile photo if provided
      if (data.containsKey('photo_url')) {
        await user.updatePhotoURL(data['photo_url']);
      }
      
      // Update additional user data in Firestore
      await _firebaseService
          .userDocument(user.uid)
          .update(data);
      
      // Get updated user data
      final userDoc = await _firebaseService
          .userDocument(user.uid)
          .get();
      
      if (!userDoc.exists) {
        throw Exception('User data not found');
      }
      
      // Create updated User model
      final userData = userDoc.data() as Map<String, dynamic>;
      final updatedUser = User.fromFirebase(user, userData);
      
      // Save updated user to local storage
      await _localStorageService.saveUser(updatedUser);
      
      return updatedUser;
    } catch (e) {
      throw Exception('Failed to update profile: $e');
    }
  }

  // Change password
  Future<void> changePassword(String currentPassword, String newPassword) async {
    try {
      final user = _firebaseService.currentUser;
      
      if (user == null) {
        throw Exception('You must be logged in to change your password');
      }
      
      // Re-authenticate with current password
      final credential = firebase_auth.EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );
      
      await user.reauthenticateWithCredential(credential);
      
      // Update password
      await user.updatePassword(newPassword);
    } on firebase_auth.FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'wrong-password':
          throw Exception('Current password is incorrect');
        case 'weak-password':
          throw Exception('New password is too weak');
        case 'requires-recent-login':
          throw Exception('Please log in again before changing your password');
        default:
          throw Exception('Failed to change password: ${e.message}');
      }
    } catch (e) {
      throw Exception('Failed to change password: $e');
    }
  }
}