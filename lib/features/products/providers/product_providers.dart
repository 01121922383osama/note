import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/product_model.dart';
import '../repository/product_repository.dart';

/// مزود مستودع المنتجات
final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepository();
});

/// مزود حالة المنتجات لإدارة قائمة المنتجات والبحث
class ProductsNotifier extends StateNotifier<AsyncValue<List<Product>>> {
  final ProductRepository _productRepository;

  ProductsNotifier(this._productRepository) : super(const AsyncValue.loading());

  /// تحميل جميع المنتجات
  Future<void> loadProducts() async {
    state = const AsyncValue.loading();
    try {
      final products = await _productRepository.getAllProducts();
      state = AsyncValue.data(products);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  /// البحث في المنتجات
  Future<void> searchProducts(String query) async {
    if (query.isEmpty) {
      await loadProducts();
      return;
    }

    state = const AsyncValue.loading();
    try {
      final products = await _productRepository.searchProducts(query);
      state = AsyncValue.data(products);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  /// تحميل المنتجات حسب الفئة
  Future<void> loadProductsByCategory(String category) async {
    state = const AsyncValue.loading();
    try {
      final products = await _productRepository.getProductsByCategory(category);
      state = AsyncValue.data(products);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }
}

/// مزود المنتجات
final productsProvider =
    StateNotifierProvider<ProductsNotifier, AsyncValue<List<Product>>>((ref) {
      final productRepository = ref.watch(productRepositoryProvider);
      return ProductsNotifier(productRepository);
    });

/// مزود منتج محدد بالمعرف
final productProvider = FutureProvider.family<Product, int>((
  ref,
  productId,
) async {
  final productRepository = ref.watch(productRepositoryProvider);
  return await productRepository.getProductById(productId);
});

/// مزود الفئات
final categoriesProvider = FutureProvider<List<String>>((ref) async {
  final productRepository = ref.watch(productRepositoryProvider);
  return await productRepository.getCategories();
});
