import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../products/models/product_model.dart';
import '../models/cart_item_model.dart';
import '../repository/cart_repository.dart';

/// مزود مستودع السلة
final cartRepositoryProvider = Provider<CartRepository>((ref) {
  return CartRepository();
});

/// مزود حالة السلة لإدارة عناصر السلة
class CartNotifier extends StateNotifier<AsyncValue<List<CartItem>>> {
  final CartRepository _cartRepository;

  CartNotifier(this._cartRepository) : super(const AsyncValue.loading());

  /// تحميل عناصر السلة
  Future<void> loadCartItems() async {
    state = const AsyncValue.loading();
    try {
      final items = await _cartRepository.getCartItems();
      state = AsyncValue.data(items);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  /// إضافة منتج إلى السلة
  Future<void> addToCart(Product product, {int quantity = 1}) async {
    try {
      final cartItem = CartItem.fromProduct(product, quantity: quantity);
      await _cartRepository.addToCart(cartItem);
      await loadCartItems(); // إعادة تحميل عناصر السلة
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  /// تحديث كمية عنصر في السلة
  Future<void> updateQuantity(String itemId, int quantity) async {
    try {
      await _cartRepository.updateQuantity(itemId, quantity);
      await loadCartItems(); // إعادة تحميل عناصر السلة
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  /// حذف عنصر من السلة
  Future<void> removeFromCart(String itemId) async {
    try {
      await _cartRepository.removeFromCart(itemId);
      await loadCartItems(); // إعادة تحميل عناصر السلة
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  /// مسح جميع عناصر السلة
  Future<void> clearCart() async {
    try {
      await _cartRepository.clearCart();
      state = const AsyncValue.data([]);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }
}

/// مزود السلة
final cartProvider =
    StateNotifierProvider<CartNotifier, AsyncValue<List<CartItem>>>((ref) {
      final cartRepository = ref.watch(cartRepositoryProvider);
      return CartNotifier(cartRepository);
    });

/// مزود السعر الإجمالي للسلة
final cartTotalProvider = FutureProvider<double>((ref) async {
  final cartRepository = ref.watch(cartRepositoryProvider);
  return await cartRepository.getTotalPrice();
});

/// مزود عدد عناصر السلة
final cartItemCountProvider = FutureProvider<int>((ref) async {
  final cartRepository = ref.watch(cartRepositoryProvider);
  return await cartRepository.getItemCount();
});

/// مزود السعر الإجمالي للسلة من الحالة
final cartTotalFromStateProvider = Provider<double>((ref) {
  final cartState = ref.watch(cartProvider);
  return cartState.when(
    data: (items) => items.fold(0.0, (sum, item) => sum + item.totalPrice),
    loading: () => 0.0,
    error: (_, __) => 0.0,
  );
});

/// مزود عدد عناصر السلة من الحالة
final cartItemCountFromStateProvider = Provider<int>((ref) {
  final cartState = ref.watch(cartProvider);
  return cartState.when(
    data: (items) => items.fold(0, (sum, item) => sum + item.quantity),
    loading: () => 0,
    error: (_, __) => 0,
  );
});
