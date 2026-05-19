import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/product.dart';

class CartService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser?.uid ?? '';

  CollectionReference get _cartRef =>
      _firestore.collection('users').doc(_uid).collection('cart');

  // Stream of cart items
  Stream<List<Map<String, dynamic>>> getCartStream() {
    if (_uid.isEmpty) return Stream.value([]);
    return _cartRef.orderBy('addedAt', descending: true).snapshots().map(
        (snapshot) => snapshot.docs.map((doc) => doc.data() as Map<String, dynamic>).toList());
  }

  // Add to cart
  Future<void> addToCart(CartItem item) async {
    if (_uid.isEmpty) return;
    
    // Check if item exists (same product, size, color)
    final docId = '${item.product.id}_${item.selectedSize}_${item.selectedColor}';
    final doc = await _cartRef.doc(docId).get();

    if (doc.exists) {
      await _cartRef.doc(docId).update({
        'quantity': FieldValue.increment(1),
        'totalPrice': FieldValue.increment(item.product.price),
      });
    } else {
      await _cartRef.doc(docId).set(item.toMap());
    }
  }

  // Update quantity
  Future<void> updateQuantity(String docId, int change, double price) async {
    if (_uid.isEmpty) return;
    
    final doc = await _cartRef.doc(docId).get();
    if (doc.exists) {
      final currentQty = doc.get('quantity') as int;
      if (currentQty + change <= 0) {
        await _cartRef.doc(docId).delete();
      } else {
        await _cartRef.doc(docId).update({
          'quantity': FieldValue.increment(change),
          'totalPrice': FieldValue.increment(price * change),
        });
      }
    }
  }

  // Remove item
  Future<void> removeItem(String docId) async {
    if (_uid.isEmpty) return;
    await _cartRef.doc(docId).delete();
  }

  // Clear cart
  Future<void> clearCart() async {
    if (_uid.isEmpty) return;
    final snapshot = await _cartRef.get();
    final batch = _firestore.batch();
    for (var doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}
