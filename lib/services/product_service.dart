import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/product.dart';

class ProductService {
  static const String _hiveBoxName = 'products_cache';
  static const String _firestoreCollection = 'products';

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  Box<dynamic>? _box;

  final StreamController<List<Product>> _productsController =
      StreamController<List<Product>>.broadcast();

  Stream<List<Product>> get productsStream => _productsController.stream;

  Future<void> init() async {
    _box = await Hive.openBox(_hiveBoxName);
    _productsController.add(_loadFromCache());
    _listenToFirestore();
  }

  List<Product> _loadFromCache() {
    if (_box == null) return [];
    return _box!.values
        .map((e) => _mapToProduct(Map<String, dynamic>.from(e as Map)))
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  void _saveToCache(List<Product> products) {
    if (_box == null) return;
    _box!.clear();
    for (final p in products) {
      _box!.put(p.id, {...p.toFirestore(), 'id': p.id});
    }
  }

  Product _mapToProduct(Map<String, dynamic> data) {
    return Product(
      id: data['id'] ?? '',
      name: data['name'] ?? '',
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      category: data['category'],
    );
  }

  void _listenToFirestore() {
    _firestore
        .collection(_firestoreCollection)
        .orderBy('name')
        .snapshots()
        .listen(
      (snapshot) {
        final products = snapshot.docs
            .map((doc) => Product.fromFirestore(
                doc.data() as Map<String, dynamic>, doc.id))
            .toList();
        _saveToCache(products);
        _productsController.add(products);
      },
      onError: (e) {
        debugPrint('❌ Firestore stream error: $e');
        _productsController.add(_loadFromCache());
      },
    );
  }

  Future<bool> addProduct(String name, double price,
      {String? category}) async {
    try {
      final docRef =
          await _firestore.collection(_firestoreCollection).add({
        'name': name.trim(),
        'price': price,
        'category': category ?? '',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      final newProduct = Product(
          id: docRef.id,
          name: name.trim(),
          price: price,
          category: category);
      final cached = _loadFromCache();
      cached.add(newProduct);
      cached.sort((a, b) => a.name.compareTo(b.name));
      _saveToCache(cached);
      _productsController.add(cached);
      return true;
    } catch (e) {
      debugPrint('❌ addProduct error: $e');
      return false;
    }
  }

  Future<bool> updateProduct(String id, String name, double price,
      {String? category}) async {
    try {
      await _firestore.collection(_firestoreCollection).doc(id).update({
        'name': name.trim(),
        'price': price,
        'category': category ?? '',
        'updatedAt': FieldValue.serverTimestamp(),
      });
      final cached = _loadFromCache();
      final idx = cached.indexWhere((p) => p.id == id);
      if (idx != -1) {
        cached[idx] = Product(
            id: id, name: name.trim(), price: price, category: category);
        cached.sort((a, b) => a.name.compareTo(b.name));
        _saveToCache(cached);
        _productsController.add(cached);
      }
      return true;
    } catch (e) {
      debugPrint('❌ updateProduct error: $e');
      return false;
    }
  }

  Future<bool> deleteProduct(String id) async {
    try {
      await _firestore.collection(_firestoreCollection).doc(id).delete();
      final cached = _loadFromCache();
      cached.removeWhere((p) => p.id == id);
      _saveToCache(cached);
      _productsController.add(cached);
      return true;
    } catch (e) {
      debugPrint('❌ deleteProduct error: $e');
      return false;
    }
  }

  List<Product> getCachedProducts() => _loadFromCache();

  void dispose() {
    _productsController.close();
    _box?.close();
  }
}