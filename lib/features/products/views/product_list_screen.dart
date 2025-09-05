import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/product_model.dart';
import '../providers/product_providers.dart';

/// شاشة عرض قائمة المنتجات مع إمكانية البحث
/// تعرض المنتجات في شبكة متجاوبة مع إمكانية البحث والتصفية
class ProductListScreen extends ConsumerStatefulWidget {
  const ProductListScreen({super.key});

  @override
  ConsumerState<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends ConsumerState<ProductListScreen> {
  // متحكم في حقل البحث
  final _searchController = TextEditingController();
  // نص البحث الحالي
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    // تحميل المنتجات عند بدء تشغيل الشاشة
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(productsProvider.notifier).loadProducts();
    });
  }

  @override
  void dispose() {
    // تنظيف المتحكم عند إغلاق الشاشة
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // مراقبة حالة المنتجات من مزود الحالة
    final productsState = ref.watch(productsProvider);

    return Scaffold(
      body: Column(
        children: [
          // شريط البحث
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SearchBar(
              controller: _searchController,
              hintText: 'Search products...',
              // أيقونة البحث
              leading: const Icon(Icons.search),
              // أزرار إضافية في شريط البحث
              trailing: [
                // زر مسح البحث (يظهر فقط عند وجود نص)
                if (_searchQuery.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchController.clear();
                      setState(() {
                        _searchQuery = '';
                      });
                      ref.read(productsProvider.notifier).loadProducts();
                    },
                  ),
              ],
              // معالج تغيير نص البحث
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
                if (value.isEmpty) {
                  // تحميل جميع المنتجات عند مسح البحث
                  ref.read(productsProvider.notifier).loadProducts();
                } else {
                  // البحث في المنتجات
                  ref.read(productsProvider.notifier).searchProducts(value);
                }
              },
            ),
          ),

          // قائمة المنتجات
          Expanded(
            child: productsState.when(
              // حالة نجاح تحميل المنتجات
              data: (products) {
                // عرض رسالة عدم وجود منتجات
                if (products.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // أيقونة عدم وجود نتائج
                        Icon(Icons.search_off, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        // نص عدم وجود منتجات
                        Text(
                          'No products found',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                }

                // بناء شبكة متجاوبة حسب حجم الشاشة
                return LayoutBuilder(
                  builder: (context, constraints) {
                    // تحديد عدد الأعمدة ونسبة العرض للارتفاع حسب حجم الشاشة
                    int crossAxisCount;
                    double childAspectRatio;

                    if (constraints.maxWidth > 1200) {
                      // الشاشات الكبيرة (سطح المكتب)
                      crossAxisCount = 4;
                      childAspectRatio = 0.8;
                    } else if (constraints.maxWidth > 800) {
                      // الشاشات المتوسطة (الأجهزة اللوحية)
                      crossAxisCount = 3;
                      childAspectRatio = 0.75;
                    } else if (constraints.maxWidth > 600) {
                      // الأجهزة اللوحية الصغيرة
                      crossAxisCount = 2;
                      childAspectRatio = 0.7;
                    } else {
                      // الهواتف المحمولة
                      crossAxisCount = 2;
                      childAspectRatio = 0.65;
                    }

                    // شبكة عرض المنتجات
                    return GridView.builder(
                      padding: const EdgeInsets.all(16),
                      // إعدادات الشبكة
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount, // عدد الأعمدة
                        childAspectRatio:
                            childAspectRatio, // نسبة العرض للارتفاع
                        crossAxisSpacing: 16, // المسافة الأفقية بين العناصر
                        mainAxisSpacing: 16, // المسافة العمودية بين العناصر
                      ),
                      itemCount: products.length, // عدد المنتجات
                      // بناء كل عنصر في الشبكة
                      itemBuilder: (context, index) {
                        final product = products[index];
                        return ProductCard(
                          product: product,
                          onTap: () => context.go('/product/${product.id}'),
                        );
                      },
                    );
                  },
                );
              },
              // حالة التحميل
              loading: () => const Center(child: CircularProgressIndicator()),
              // حالة الخطأ
              error: (error, stackTrace) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // أيقونة الخطأ
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    // رسالة الخطأ
                    Text(
                      'Error loading products',
                      style: TextStyle(fontSize: 18, color: Colors.red[700]),
                    ),
                    const SizedBox(height: 8),
                    // تفاصيل الخطأ
                    Text(
                      error.toString(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    // زر إعادة المحاولة
                    ElevatedButton(
                      onPressed: () {
                        ref.read(productsProvider.notifier).loadProducts();
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// بطاقة عرض المنتج
/// تعرض معلومات المنتج الأساسية مع الصورة والسعر والتقييم
class ProductCard extends StatelessWidget {
  final Product product; // بيانات المنتج
  final VoidCallback onTap; // دالة النقر على البطاقة

  const ProductCard({super.key, required this.product, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4, // ظل البطاقة
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap, // معالج النقر
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // صورة المنتج
            Expanded(
              flex: 2, // نسبة مساحة الصورة
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(12),
                  ),
                  // صورة المنتج من الإنترنت
                  image: DecorationImage(
                    image: NetworkImage(product.thumbnail),
                    fit: BoxFit.cover,
                    onError: (exception, stackTrace) {
                      // معالجة خطأ تحميل الصورة
                    },
                  ),
                ),
                // عرض علامة الخصم إذا كان متوفراً
                child: product.discountPercentage > 0
                    ? Align(
                        alignment: Alignment.topLeft,
                        child: Container(
                          margin: const EdgeInsets.all(8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '-${product.discountPercentage.toInt()}%',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      )
                    : null,
              ),
            ),

            // تفاصيل المنتج
            Expanded(
              flex: 3, // نسبة مساحة التفاصيل
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // عنوان المنتج
                    Flexible(
                      child: Text(
                        product.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                        maxLines: 2, // سطرين كحد أقصى
                        overflow: TextOverflow.ellipsis, // تقصير النص الطويل
                      ),
                    ),
                    const SizedBox(height: 2),

                    // ماركة المنتج
                    Text(
                      product.brand,
                      style: TextStyle(color: Colors.grey[600], fontSize: 10),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),

                    // السعر
                    Row(
                      children: [
                        // السعر المخفض
                        Flexible(
                          child: Text(
                            '\$${product.discountedPrice.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                              fontSize: 14,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        // السعر الأصلي (إذا كان هناك خصم)
                        if (product.discountPercentage > 0) ...[
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              '\$${product.price.toStringAsFixed(2)}',
                              style: const TextStyle(
                                decoration:
                                    TextDecoration.lineThrough, // خط مشطوب
                                color: Colors.grey,
                                fontSize: 10,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ],
                    ),

                    const SizedBox(height: 2),

                    // التقييم
                    Row(
                      children: [
                        // أيقونة النجمة
                        const Icon(Icons.star, color: Colors.amber, size: 12),
                        const SizedBox(width: 2),
                        // رقم التقييم
                        Flexible(
                          child: Text(
                            product.rating.toString(),
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
