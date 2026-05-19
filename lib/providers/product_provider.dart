import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/product_service.dart';

class ProductProvider extends ChangeNotifier {
  final ProductService _productService = ProductService();
  
  String _selectedCategory = 'All';
  String get selectedCategory => _selectedCategory;

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  // Stream of products based on selected category
  Stream<List<Product>> get productsStream {
    return _productService.getProductsByCategory(_selectedCategory);
  }

  // Stream of featured products
  Stream<List<Product>> get featuredProductsStream {
    return _productService.getFeaturedProducts();
  }

  // Seed method to be called from UI
  Future<String> seedInitialData() async {
    try {
      await _productService.seedProducts();
      return 'Success: Products added to Firestore!';
    } catch (e) {
      return 'Error: ${e.toString()}';
    }
  }
}
