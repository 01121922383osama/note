import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/cart_item_model.dart';

/// مستودع السلة
/// يتعامل مع جميع عمليات حفظ واسترجاع عناصر السلة
class CartRepository {
  // مفتاح حفظ عناصر السلة في SharedPreferences
  static const String _cartKey = 'cart_items';

  /// جلب عناصر السلة من التخزين المحلي
  Future<List<CartItem>> getCartItems() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cartJson = prefs.getString(_cartKey);

      if (cartJson != null) {
        // تحليل البيانات المحفوظة
        final List<dynamic> cartList = json.decode(cartJson);
        return cartList.map((json) => CartItem.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// حفظ عناصر السلة في التخزين المحلي
  Future<void> saveCartItems(List<CartItem> items) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // تحويل العناصر إلى JSON وحفظها
      final cartJson = json.encode(items.map((item) => item.toJson()).toList());
      await prefs.setString(_cartKey, cartJson);
    } catch (e) {
      throw Exception('Failed to save cart items: $e');
    }
  }

  /// إضافة عنصر إلى السلة
  Future<void> addToCart(CartItem item) async {
    try {
      final items = await getCartItems();

      // التحقق من وجود العنصر مسبقاً
      final existingIndex = items.indexWhere(
        (existingItem) => existingItem.productId == item.productId,
      );

      if (existingIndex != -1) {
        // تحديث الكمية إذا كان العنصر موجوداً
        items[existingIndex] = items[existingIndex].copyWith(
          quantity: items[existingIndex].quantity + item.quantity,
        );
      } else {
        // إضافة عنصر جديد
        items.add(item);
      }

      await saveCartItems(items);
    } catch (e) {
      throw Exception('Failed to add item to cart: $e');
    }
  }

  /// تحديث كمية عنصر في السلة
  Future<void> updateQuantity(String itemId, int quantity) async {
    try {
      final items = await getCartItems();
      final index = items.indexWhere((item) => item.id == itemId);

      if (index != -1) {
        if (quantity <= 0) {
          // حذف العنصر إذا كانت الكمية صفر أو أقل
          items.removeAt(index);
        } else {
          // تحديث الكمية
          items[index] = items[index].copyWith(quantity: quantity);
        }
        await saveCartItems(items);
      }
    } catch (e) {
      throw Exception('Failed to update quantity: $e');
    }
  }

  /// حذف عنصر من السلة
  Future<void> removeFromCart(String itemId) async {
    try {
      final items = await getCartItems();
      // حذف العنصر المحدد
      items.removeWhere((item) => item.id == itemId);
      await saveCartItems(items);
    } catch (e) {
      throw Exception('Failed to remove item from cart: $e');
    }
  }

  /// مسح جميع عناصر السلة
  Future<void> clearCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_cartKey);
    } catch (e) {
      throw Exception('Failed to clear cart: $e');
    }
  }

  /// حساب السعر الإجمالي للسلة
  Future<double> getTotalPrice() async {
    try {
      final items = await getCartItems();
      return items.fold<double>(0.0, (sum, item) => sum + item.totalPrice);
    } catch (e) {
      return 0.0;
    }
  }

  /// حساب عدد العناصر في السلة
  Future<int> getItemCount() async {
    try {
      final items = await getCartItems();
      return items.fold<int>(0, (sum, item) => sum + item.quantity);
    } catch (e) {
      return 0;
    }
  }
}
