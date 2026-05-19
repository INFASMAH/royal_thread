import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/order_model.dart';
import 'cart_service.dart';

class OrderService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final CartService _cartService = CartService();

  String get _uid => _auth.currentUser?.uid ?? '';

  // Place order
  Future<String?> placeOrder(OrderModel order) async {
    try {
      if (_uid.isEmpty) return 'Please login to place order';
      
      final docRef = _firestore.collection('orders').doc();
      final finalOrder = OrderModel(
        orderId: docRef.id,
        userId: _uid,
        customerName: order.customerName,
        phone: order.phone,
        address: order.address,
        city: order.city,
        postalCode: order.postalCode,
        items: order.items,
        totalAmount: order.totalAmount,
        orderStatus: order.orderStatus,
        paymentMethod: order.paymentMethod,
        createdAt: DateTime.now(),
      );

      await docRef.set(finalOrder.toMap());
      
      // Clear cart after order
      await _cartService.clearCart();
      
      return null; // Success
    } catch (e) {
      return e.toString();
    }
  }

  // Fetch orders for current user
  Stream<List<OrderModel>> getMyOrders() {
    if (_uid.isEmpty) return Stream.value([]);
    return _firestore
        .collection('orders')
        .where('userId', isEqualTo: _uid)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderModel.fromMap(doc.data()))
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt)));
  }
}
