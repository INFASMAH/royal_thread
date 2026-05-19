import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../services/firebase_service.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();
  UserModel? _user;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _user != null;

  // Initialize and listen to auth changes
  AuthProvider() {
    _firebaseService.authStateChanges.listen((User? firebaseUser) async {
      if (firebaseUser != null) {
        final userData = await _firebaseService.getUserData(firebaseUser.uid);
        if (userData != null) {
          final paymentData = await _firebaseService.getPaymentData(firebaseUser.uid);
          if (paymentData != null) {
            userData.cardNumber = paymentData['cardNumber'] ?? '';
            userData.cardHolderName = paymentData['cardHolderName'] ?? '';
            userData.cardExpiry = paymentData['cardExpiry'] ?? '';
          }
          _user = userData;
        }
      } else {
        _user = null;
      }
      notifyListeners();
    });
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Login logic
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final creds = await _firebaseService.login(email, password);
      _user = await _firebaseService.getUserData(creds.user!.uid);
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _getAuthErrorMessage(e.code);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'An unexpected error occurred';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Register logic
  Future<bool> register(String name, String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final creds = await _firebaseService.register(email, password);
      
      final newUser = UserModel(
        id: creds.user!.uid,
        fullName: name,
        email: email,
        createdAt: DateTime.now(),
      );

      await _firebaseService.saveUserData(newUser);
      _user = newUser;
      
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _getAuthErrorMessage(e.code);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Failed to create account';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Logout logic
  Future<void> logout() async {
    await _firebaseService.logout();
    _user = null;
    notifyListeners();
  }

  // Update profile in Firestore
  Future<void> updateProfile({
    String? fullName,
    String? phoneNumber,
    String? address,
    String? cardNumber,
    String? cardHolderName,
    String? cardExpiry,
  }) async {
    if (_user == null) return;

    final updatedUser = UserModel(
      id: _user!.id,
      fullName: fullName ?? _user!.fullName,
      email: _user!.email,
      phoneNumber: phoneNumber ?? _user!.phoneNumber,
      address: address ?? _user!.address,
      cardNumber: cardNumber ?? _user!.cardNumber,
      cardHolderName: cardHolderName ?? _user!.cardHolderName,
      cardExpiry: cardExpiry ?? _user!.cardExpiry,
      createdAt: _user!.createdAt,
    );

    try {
      await _firebaseService.saveUserData(updatedUser);
      
      // Save payment details to sub-collection
      if (cardNumber != null || cardHolderName != null || cardExpiry != null) {
        await _firebaseService.savePaymentData(updatedUser.id, {
          'cardNumber': cardNumber ?? updatedUser.cardNumber,
          'cardHolderName': cardHolderName ?? updatedUser.cardHolderName,
          'cardExpiry': cardExpiry ?? updatedUser.cardExpiry,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      _user = updatedUser;
      notifyListeners();
      debugPrint('✅ Firestore Update Success for User: ${_user!.id}');
    } catch (e) {
      debugPrint('❌ Firestore Update Error: $e');
      rethrow;
    }
  }

  // Helper to translate Firebase error codes
  String _getAuthErrorMessage(String code) {
    switch (code) {
      case 'user-not-found': return 'No user found with this email.';
      case 'wrong-password': return 'Incorrect password.';
      case 'email-already-in-use': return 'Email is already registered.';
      case 'weak-password': return 'Password is too weak.';
      case 'invalid-email': return 'Invalid email format.';
      default: return 'Authentication failed. Please try again.';
    }
  }
}
