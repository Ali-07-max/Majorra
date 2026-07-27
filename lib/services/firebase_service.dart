import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseService {
  // Firebase Auth instance
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  // Firestore instance
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Get current Firebase user
  User? get currentUser => _auth.currentUser;
  
  // Get Firebase Auth instance
  FirebaseAuth get auth => _auth;
  
  // Get Firestore instance
  FirebaseFirestore get firestore => _firestore;
  
  // User collection reference
  CollectionReference get usersCollection => _firestore.collection('users');
  
  // Products collection reference
  CollectionReference get productsCollection => _firestore.collection('products');
  
  // Cart collection reference for a specific user
  CollectionReference userCartCollection(String userId) {
    return _firestore.collection('users').doc(userId).collection('cart');
  }
  
  // Orders collection reference for a specific user
  CollectionReference userOrdersCollection(String userId) {
    return _firestore.collection('users').doc(userId).collection('orders');
  }
  
  // Categories collection reference
  CollectionReference get categoriesCollection => _firestore.collection('categories');
  
  // Get user document reference
  DocumentReference userDocument(String userId) {
    return usersCollection.doc(userId);
  }
  
  // Get product document reference
  DocumentReference productDocument(String productId) {
    return productsCollection.doc(productId);
  }
  
  // Initialize Firebase
  static Future<void> initialize() async {
    await Firebase.initializeApp();
  }
}