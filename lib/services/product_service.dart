import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';

class ProductService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  CollectionReference get _productsCollection => _firestore.collection('products');

  Future<List<Product>> fetchProducts() async {
    try {
      final snapshot = await _productsCollection.get();
      return _parseSnapshot(snapshot);
    } catch (e) {
      throw FirebaseException(
        plugin: 'ProductService',
        message: 'Failed to fetch products: ${e.toString()}',
      );
    }
  }

  Future<List<Product>> fetchProductsByCategory(String category) async {
    try {
      final snapshot = await _productsCollection
          .where('category', isEqualTo: category)
          .get();
      return _parseSnapshot(snapshot);
    } catch (e) {
      throw FirebaseException(
        plugin: 'ProductService',
        message: 'Failed to fetch category products: ${e.toString()}',
      );
    }
  }

  Future<Product?> getProductById(String id) async {
    try {
      final doc = await _productsCollection.doc(id).get();
      return doc.exists ? Product.fromFirestore(doc.data() as Map<String, dynamic>, doc.id) : null;
    } catch (e) {
      throw FirebaseException(
        plugin: 'ProductService',
        message: 'Failed to get product by ID: ${e.toString()}',
      );
    }
  }

  Future<void> addProduct(Product product) async {
    try {
      await _productsCollection.doc(product.id).set(product.toFirestore());
    } catch (e) {
      throw FirebaseException(
        plugin: 'ProductService',
        message: 'Failed to add product: ${e.toString()}',
      );
    }
  }

  Future<void> updateProduct(Product product) async {
    try {
      await _productsCollection.doc(product.id).update(product.toFirestore());
    } catch (e) {
      throw FirebaseException(
        plugin: 'ProductService',
        message: 'Failed to update product: ${e.toString()}',
      );
    }
  }

  Future<void> deleteProduct(String id) async {
    try {
      await _productsCollection.doc(id).delete();
    } catch (e) {
      throw FirebaseException(
        plugin: 'ProductService',
        message: 'Failed to delete product: ${e.toString()}',
      );
    }
  }

  List<Product> _parseSnapshot(QuerySnapshot snapshot) {
    return snapshot.docs.map((doc) {
      return Product.fromFirestore(doc.data() as Map<String, dynamic>, doc.id);
    }).toList();
  }

  // Optional: Real-time updates listener
  Stream<List<Product>> get productsStream {
    return _productsCollection.snapshots().asyncMap((snapshot) {
      return _parseSnapshot(snapshot);
    });
  }
}