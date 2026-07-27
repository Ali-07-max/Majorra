import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/product_service.dart';

class ProductProvider with ChangeNotifier {
  final ProductService _service = ProductService();
  List<Product> _allProducts = [];
  List<Product> _categoryProducts = [];
  List<Product> _productbyid = [];
  bool _isLoading = false;

  List<Product> get allProducts => _allProducts;
  List<Product> get categoryProducts => _categoryProducts;
  List<Product> get getProductById => _productbyid;
  bool get isLoading => _isLoading;

  Future<void> loadAllProducts() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      _allProducts = await _service.fetchProducts();
    } catch (e) {
      throw Exception('Failed to load products: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadProductsByCategory(String category) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      _categoryProducts = await _service.fetchProductsByCategory(category);
    } catch (e) {
      throw Exception('Failed to load category products: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  Future <void> loadProductsByProductId(String id) async{
_isLoading = true;
notifyListeners();
try{
 _productbyid = (await _service.getProductById(id)) as List<Product>;

}catch(e){

  throw Exception("Failed to load Product $e");
}finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearCategoryProducts() {
    _categoryProducts = [];
    notifyListeners();
  }
}