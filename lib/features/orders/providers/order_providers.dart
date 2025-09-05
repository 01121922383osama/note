import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../cart/models/cart_item_model.dart';
import '../models/order_model.dart';
import '../repository/order_repository.dart';

/// مزود مستودع الطلبات
final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return OrderRepository();
});

/// مزود حالة الطلبات لإدارة طلبات المستخدم
class OrdersNotifier extends StateNotifier<AsyncValue<List<Order>>> {
  final OrderRepository _orderRepository;
  final String _userId;

  OrdersNotifier(this._orderRepository, this._userId)
    : super(const AsyncValue.loading());

  /// تحميل طلبات المستخدم
  Future<void> loadOrders() async {
    state = const AsyncValue.loading();
    try {
      final orders = await _orderRepository.getOrders(_userId);
      state = AsyncValue.data(orders);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  /// إنشاء طلب جديد من عناصر السلة
  Future<void> createOrder(List<CartItem> cartItems) async {
    try {
      final order = Order.fromCartItems(_userId, cartItems);
      await _orderRepository.saveOrder(order);
      await loadOrders(); // إعادة تحميل الطلبات
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }
}

/// مزود الطلبات للمستخدم المحدد
final ordersProvider =
    StateNotifierProvider.family<
      OrdersNotifier,
      AsyncValue<List<Order>>,
      String
    >((ref, userId) {
      final orderRepository = ref.watch(orderRepositoryProvider);
      return OrdersNotifier(orderRepository, userId);
    });

/// مزود الطلبات الحديثة
final recentOrdersProvider = FutureProvider.family<List<Order>, String>((
  ref,
  userId,
) async {
  final orderRepository = ref.watch(orderRepositoryProvider);
  return await orderRepository.getRecentOrders(userId, limit: 10);
});

/// مزود طلب محدد بالمعرف
final orderByIdProvider = FutureProvider.family<Order?, (String, String)>((
  ref,
  params,
) async {
  final orderRepository = ref.watch(orderRepositoryProvider);
  final (orderId, userId) = params;
  return await orderRepository.getOrderById(orderId, userId);
});
