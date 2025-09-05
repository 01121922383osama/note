import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product_model.dart';

/// مستودع المنتجات
/// يتعامل مع جميع عمليات جلب المنتجات من API
class ProductRepository {
  // الرابط الأساسي لـ API
  static const String _baseUrl = 'https://dummyjson.com';

  /// جلب جميع المنتجات
  Future<List<Product>> getAllProducts() async {
    try {
      // إرسال طلب HTTP لجلب المنتجات
      final response = await http.get(
        Uri.parse('$_baseUrl/products'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        // تحليل البيانات المستلمة
        final data = json.decode(response.body);
        final products = (data['products'] as List)
            .map((json) => Product.fromJson(json))
            .toList();
        return products;
      } else {
        throw Exception('Failed to load products: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load products: $e');
    }
  }

  /// جلب منتج محدد بالمعرف
  Future<Product> getProductById(int id) async {
    try {
      // إرسال طلب HTTP لجلب منتج محدد
      final response = await http.get(
        Uri.parse('$_baseUrl/products/$id'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        // تحليل البيانات المستلمة
        final data = json.decode(response.body);
        return Product.fromJson(data);
      } else {
        throw Exception('Failed to load product: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load product: $e');
    }
  }

  /// البحث في المنتجات
  Future<List<Product>> searchProducts(String query) async {
    try {
      // إرسال طلب HTTP للبحث في المنتجات
      final response = await http.get(
        Uri.parse('$_baseUrl/products/search?q=$query'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        // تحليل البيانات المستلمة
        final data = json.decode(response.body);
        final products = (data['products'] as List)
            .map((json) => Product.fromJson(json))
            .toList();
        return products;
      } else {
        throw Exception('Failed to search products: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to search products: $e');
    }
  }

  /// جلب قائمة الفئات
  Future<List<String>> getCategories() async {
    try {
      // إرسال طلب HTTP لجلب الفئات
      final response = await http.get(
        Uri.parse('$_baseUrl/products/categories'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        // تحليل البيانات المستلمة
        final data = json.decode(response.body);
        return List<String>.from(data);
      } else {
        throw Exception('Failed to load categories: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load categories: $e');
    }
  }

  /// جلب المنتجات حسب الفئة
  Future<List<Product>> getProductsByCategory(String category) async {
    try {
      // إرسال طلب HTTP لجلب المنتجات حسب الفئة
      final response = await http.get(
        Uri.parse('$_baseUrl/products/category/$category'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        // تحليل البيانات المستلمة
        final data = json.decode(response.body);
        final products = (data['products'] as List)
            .map((json) => Product.fromJson(json))
            .toList();
        return products;
      } else {
        throw Exception(
          'Failed to load products by category: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Failed to load products by category: $e');
    }
  }
}
