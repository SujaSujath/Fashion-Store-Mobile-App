import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

class CartProvider extends ChangeNotifier {
  final Map<String, CartItem> _items = {};
  StreamSubscription<QuerySnapshot>? _cartSubscription;
  StreamSubscription<User?>? _authSubscription;

  CartProvider() {
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        _listenToCart(user.uid);
      } else {
        _cartSubscription?.cancel();
        _items.clear();
        notifyListeners();
      }
    });
  }

  void _listenToCart(String uid) {
    _cartSubscription?.cancel();
    _cartSubscription = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('cart')
        .snapshots()
        .listen((snapshot) {
      _items.clear();
      for (var doc in snapshot.docs) {
        _items[doc.id] = CartItem.fromMap(doc.data());
      }
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _cartSubscription?.cancel();
    _authSubscription?.cancel();
    super.dispose();
  }

  Map<String, CartItem> get items => _items;

  int get itemCount => _items.length;

  double get totalAmount {
    var total = 0.0;
    _items.forEach((key, item) {
      total += item.product.price * item.quantity;
    });
    return total;
  }

  Future<void> addItem(Product product) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('cart')
        .doc(product.id);

    // Optimistic update
    if (_items.containsKey(product.id)) {
      _items.update(
        product.id,
        (existing) => CartItem(
          product: existing.product,
          quantity: existing.quantity + 1,
        ),
      );
    } else {
      _items.putIfAbsent(
        product.id,
        () => CartItem(product: product),
      );
    }
    notifyListeners();

    // Firebase update
    await docRef.set({
      'product': product.toMap(),
      'quantity': FieldValue.increment(1),
    }, SetOptions(merge: true));
  }

  Future<void> removeItem(String productId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // Optimistic update
    _items.remove(productId);
    notifyListeners();

    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('cart')
        .doc(productId);

    await docRef.delete();
  }

  Future<void> removeSingleItem(String productId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    if (!_items.containsKey(productId)) return;

    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('cart')
        .doc(productId);

    if (_items[productId]!.quantity > 1) {
      // Optimistic update
      _items.update(
        productId,
        (existing) => CartItem(
          product: existing.product,
          quantity: existing.quantity - 1,
        ),
      );
      notifyListeners();

      await docRef.update({
        'quantity': FieldValue.increment(-1),
      });
    } else {
      // Optimistic update
      _items.remove(productId);
      notifyListeners();

      await docRef.delete();
    }
  }

  Future<void> clear() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // Optimistic update
    _items.clear();
    notifyListeners();

    final cartRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('cart');

    final snapshot = await cartRef.get();
    final batch = FirebaseFirestore.instance.batch();
    for (var doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}
