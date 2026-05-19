import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/cart_service.dart';

class CartProvider extends ChangeNotifier {
  final CartService _cartService = CartService();
  List<CartItem> _items = [];
  StreamSubscription? _cartSubscription;

  CartProvider() {
    _initCart();
  }

  List<CartItem> get items => _items;

  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);

  double get total => _items.fold(
        0.0,
        (sum, item) => sum + item.product.price * item.quantity,
      );

  void _initCart() {
    _cartSubscription?.cancel();
    _cartSubscription = _cartService.getCartStream().listen((data) {
      _items = data.map((map) {
        // Create a dummy product object from the cart data
        final product = Product(
          id: map['productId'],
          name: map['name'],
          description: '',
          price: (map['price'] ?? 0).toDouble(),
          category: '',
          imageUrl: map['imageUrl'],
          sizes: [],
          colors: [],
        );
        return CartItem.fromMap(map, product);
      }).toList();
      notifyListeners();
    });
  }

  bool isInCart(String productId) =>
      _items.any((item) => item.product.id == productId);

  Future<void> addItem(Product product, String size, String color) async {
    final item = CartItem(
      product: product,
      selectedSize: size,
      selectedColor: color,
    );
    await _cartService.addToCart(item);
  }

  Future<void> removeItem(String productId, String size, String color) async {
    final docId = '${productId}_${size}_${color}';
    await _cartService.removeItem(docId);
  }

  Future<void> increaseQty(CartItem item) async {
    final docId = '${item.product.id}_${item.selectedSize}_${item.selectedColor}';
    await _cartService.updateQuantity(docId, 1, item.product.price);
  }

  Future<void> decreaseQty(CartItem item) async {
    final docId = '${item.product.id}_${item.selectedSize}_${item.selectedColor}';
    await _cartService.updateQuantity(docId, -1, item.product.price);
  }

  Future<void> clear() async {
    await _cartService.clearCart();
  }

  @override
  void dispose() {
    _cartSubscription?.cancel();
    super.dispose();
  }
}
