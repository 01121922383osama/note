import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/order_model.dart';

/// مستودع الطلبات
/// يتعامل مع جميع عمليات حفظ واسترجاع الطلبات
class OrderRepository {
  // مفتاح حفظ الطلبات في SharedPreferences
  static const String _ordersKey = 'orders';

  /// جلب جميع طلبات المستخدم من التخزين المحلي
  Future<List<Order>> getOrders(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final ordersJson = prefs.getString('${_ordersKey}_$userId');

      if (ordersJson != null) {
        // تحليل البيانات المحفوظة
        final List<dynamic> ordersList = json.decode(ordersJson);
        return ordersList.map((json) => Order.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// حفظ طلب جديد
  Future<void> saveOrder(Order order) async {
    try {
      final orders = await getOrders(order.userId);
      orders.insert(0, order); // إضافة الطلب في بداية القائمة
      await _saveOrders(order.userId, orders);
    } catch (e) {
      throw Exception('Failed to save order: $e');
    }
  }

  /// حفظ قائمة الطلبات في التخزين المحلي
  Future<void> _saveOrders(String userId, List<Order> orders) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // تحويل الطلبات إلى JSON وحفظها
      final ordersJson = json.encode(
        orders.map((order) => order.toJson()).toList(),
      );
      await prefs.setString('${_ordersKey}_$userId', ordersJson);
    } catch (e) {
      throw Exception('Failed to save orders: $e');
    }
  }

  /// جلب طلب محدد بالمعرف
  Future<Order?> getOrderById(String orderId, String userId) async {
    try {
      final orders = await getOrders(userId);
      return orders.firstWhere((order) => order.id == orderId);
    } catch (e) {
      return null;
    }
  }

  /// جلب الطلبات الحديثة
  Future<List<Order>> getRecentOrders(String userId, {int limit = 10}) async {
    try {
      final orders = await getOrders(userId);
      return orders.take(limit).toList();
    } catch (e) {
      return [];
    }
  }
}
