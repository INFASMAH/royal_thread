import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';

class FirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // --- AUTH METHODS ---

  // Auth State Stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Get Current UID
  String get currentUid => _auth.currentUser?.uid ?? '';

  // Register with email and password
  Future<UserCredential> register(String email, String password) async {
    return await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // Login with email and password
  Future<UserCredential> login(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // Logout
  Future<void> logout() async {
    await _auth.signOut();
  }

  // --- FIRESTORE METHODS ---

  // Save User Data
  Future<void> saveUserData(UserModel user) async {
    await _firestore.collection('users').doc(user.id).set(user.toMap());
  }

  // Save Payment Details (Sub-collection)
  Future<void> savePaymentData(String uid, Map<String, dynamic> paymentData) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('payments')
        .doc('card')
        .set(paymentData);
  }

  // Fetch Payment Details
  Future<Map<String, dynamic>?> getPaymentData(String uid) async {
    final doc = await _firestore
        .collection('users')
        .doc(uid)
        .collection('payments')
        .doc('card')
        .get();
    return doc.exists ? doc.data() : null;
  }

  // Fetch User Data
  Future<UserModel?> getUserData(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data()!);
      }
    } catch (e) {
      print('Error fetching user data: $e');
    }
    return null;
  }
}
