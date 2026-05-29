import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';

class WishlistProvider extends ChangeNotifier {
  final Map<String, Product> _items = {};
  StreamSubscription<QuerySnapshot>? _wishlistSubscription;
  StreamSubscription<User?>? _authSubscription;

  WishlistProvider() {
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        _listenToWishlist(user.uid);
      } else {
        _wishlistSubscription?.cancel();
        _items.clear();
        notifyListeners();
      }
    });
  }

  void _listenToWishlist(String uid) {
    _wishlistSubscription?.cancel();
    _wishlistSubscription = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('wishlist')
        .snapshots()
        .listen((snapshot) {
      _items.clear();
      for (var doc in snapshot.docs) {
        _items[doc.id] = Product.fromMap(doc.data());
      }
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _wishlistSubscription?.cancel();
    _authSubscription?.cancel();
    super.dispose();
  }

  List<Product> get items => _items.values.toList();

  bool isFavorite(String productId) {
    return _items.containsKey(productId);
  }

  Future<void> toggleWishlist(Product product) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('wishlist')
        .doc(product.id);

    if (_items.containsKey(product.id)) {
      // Optimistic remove
      _items.remove(product.id);
      notifyListeners();
      await docRef.delete();
    } else {
      // Optimistic add
      _items[product.id] = product;
      notifyListeners();
      await docRef.set(product.toMap());
    }
  }
}
