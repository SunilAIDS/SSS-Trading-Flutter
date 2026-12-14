import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/product.dart';

class CartLine {
  final Product product;
  int quantity;
  CartLine({required this.product, this.quantity = 1});

  Map<String, dynamic> toJson() => {'product': product.toJson(), 'quantity': quantity};

  factory CartLine.fromJson(Map<String, dynamic> j) => CartLine(
        product: Product.fromJson(j['product'] as Map<String, dynamic>),
        quantity: (j['quantity'] as num?)?.toInt() ?? 1,
      );
}

/// Cart state persisted locally with shared_preferences.
class CartProvider extends ChangeNotifier {
  static const _key = 'sss_cart_v1';

  final List<CartLine> _lines = [];
  List<CartLine> get lines => List.unmodifiable(_lines);

  CartProvider() {
    _load();
  }

  int get count => _lines.fold(0, (sum, l) => sum + l.quantity);
  double get subtotal => _lines.fold(0, (sum, l) => sum + l.product.price * l.quantity);
  bool get isEmpty => _lines.isEmpty;

  void add(Product product, {int quantity = 1}) {
    final idx = _lines.indexWhere((l) => l.product.id == product.id);
    if (idx >= 0) {
      _lines[idx].quantity += quantity;
    } else {
      _lines.add(CartLine(product: product, quantity: quantity));
    }
    _save();
    notifyListeners();
  }

  void remove(String productId) {
    _lines.removeWhere((l) => l.product.id == productId);
    _save();
    notifyListeners();
  }

  void updateQuantity(String productId, int quantity) {
    final idx = _lines.indexWhere((l) => l.product.id == productId);
    if (idx < 0) return;
    if (quantity <= 0) {
      _lines.removeAt(idx);
    } else {
      _lines[idx].quantity = quantity;
    }
    _save();
    notifyListeners();
  }

  void clear() {
    _lines.clear();
    _save();
    notifyListeners();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw) as List<dynamic>;
      _lines
        ..clear()
        ..addAll(decoded.map((e) => CartLine.fromJson(e as Map<String, dynamic>)));
      notifyListeners();
    } catch (_) {
      // Corrupt cart data should never crash the app.
    }
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, jsonEncode(_lines.map((l) => l.toJson()).toList()));
    } catch (_) {}
  }
}
