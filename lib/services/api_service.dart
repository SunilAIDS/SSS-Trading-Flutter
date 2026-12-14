import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/order.dart';
import '../models/product.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  const ApiException(this.message, {this.statusCode});
  @override
  String toString() => message;
}

/// Thin client for the SSS Trading backend that also powers the website.
class ApiService {
  static const String baseUrl = 'https://sss-trading-backend.onrender.com';

  /// The backend stores image paths like `/saree-images/saree-12.jpeg`.
  static String imageUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    if (path.startsWith('http')) return path;
    return '$baseUrl$path';
  }

  static Future<Map<String, dynamic>> _get(String path) async {
    try {
      final res = await http.get(Uri.parse('$baseUrl$path')).timeout(const Duration(seconds: 30));
      final body = jsonDecode(utf8.decode(res.bodyBytes));
      if (res.statusCode >= 400) {
        throw ApiException(
          (body is Map && body['error'] != null) ? body['error'].toString() : 'Request failed (${res.statusCode})',
          statusCode: res.statusCode,
        );
      }
      if (body is! Map<String, dynamic>) {
        throw ApiException('Unexpected response from server');
      }
      return body;
    } on ApiException {
      rethrow;
    } catch (e) {
      throw const ApiException('Could not reach SSS Trading. Check your connection and try again.');
    }
  }

  static Future<List<Product>> fetchProducts({String? category, String? search}) async {
    final qs = <String>[];
    if (category != null && category.isNotEmpty) qs.add('category=${Uri.encodeComponent(category)}');
    if (search != null && search.isNotEmpty) qs.add('search=${Uri.encodeComponent(search)}');
    final path = '/api/products${qs.isEmpty ? '' : '?${qs.join('&')}'}';

    try {
      final res = await http.get(Uri.parse('$baseUrl$path')).timeout(const Duration(seconds: 30));
      final body = jsonDecode(utf8.decode(res.bodyBytes));
      if (res.statusCode >= 400) throw ApiException('Could not load products (${res.statusCode})');
      if (body is! List) throw ApiException('Unexpected products response');
      return body.map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw const ApiException('Could not reach SSS Trading. Check your connection and try again.');
    }
  }

  static Future<Product> fetchProduct(String id) async {
    final body = await _get('/api/products/${Uri.encodeComponent(id)}');
    return Product.fromJson(body);
  }

  static Future<List<String>> fetchCategories() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/api/categories')).timeout(const Duration(seconds: 30));
      final body = jsonDecode(utf8.decode(res.bodyBytes));
      if (res.statusCode >= 400 || body is! List) return [];
      return body.map((e) => e.toString()).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<({String orderId, double totalAmount})> placeOrder({
    required String customerName,
    required String phone,
    String? email,
    required String address,
    required String city,
    required String state,
    required String pincode,
    required List<({String productId, int quantity})> items,
    required bool giftPacking,
    required String paymentMethod,
  }) async {
    final payload = {
      'customer_name': customerName,
      'phone': phone,
      'email': email ?? '',
      'address': address,
      'city': city,
      'state': state,
      'pincode': pincode,
      'items': items.map((i) => {'product_id': i.productId, 'quantity': i.quantity}).toList(),
      'gift_packing': giftPacking,
      'payment_method': paymentMethod,
    };

    try {
      final res = await http
          .post(
            Uri.parse('$baseUrl/api/orders'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 45));
      final body = jsonDecode(utf8.decode(res.bodyBytes));
      if (res.statusCode >= 400) {
        throw ApiException(
          (body is Map && body['error'] != null) ? body['error'].toString() : 'Could not place order (${res.statusCode})',
          statusCode: res.statusCode,
        );
      }
      return (
        orderId: body['order_id'].toString(),
        totalAmount: (body['total_amount'] as num?)?.toDouble() ?? 0,
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw const ApiException('Could not reach SSS Trading. Your order was NOT placed - please try again.');
    }
  }

  static Future<Order> trackOrder(String identifier) async {
    final body = await _get('/api/track/${Uri.encodeComponent(identifier)}');
    return Order.fromJson(body);
  }

  static Future<List<Order>> trackByPhone(String phone) async {
    final body = await _get('/api/track/phone/${Uri.encodeComponent(phone)}');
    final list = body['orders'];
    if (list is! List) throw ApiException('Unexpected tracking response');
    return list.map((e) => Order.fromJson(e as Map<String, dynamic>)).toList();
  }
}
