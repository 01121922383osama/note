import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../cart/providers/cart_providers.dart';
import '../models/product_model.dart';
import '../providers/product_providers.dart';

/// شاشة تفاصيل المنتج
/// تعرض معلومات المنتج الكاملة مع إمكانية إضافته للسلة
class ProductDetailScreen extends ConsumerWidget {
  final int productId; // معرف المنتج

  const ProductDetailScreen({super.key, required this.productId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // مراقبة بيانات المنتج من مزود الحالة
    final productAsync = ref.watch(productProvider(productId));
    // الحصول على مزود السلة لإضافة المنتج
    final cartNotifier = ref.read(cartProvider.notifier);

    return Scaffold(
      body: productAsync.when(
        // حالة نجاح تحميل المنتج
        data: (product) => ProductDetailContent(
          product: product,
          onAddToCart: () {
            // إضافة المنتج للسلة
            cartNotifier.addToCart(product);
            // عرض رسالة نجاح
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Product added to cart!'),
                backgroundColor: Colors.green,
              ),
            );
          },
        ),
        // حالة التحميل
        loading: () => const Center(child: CircularProgressIndicator()),
        // حالة الخطأ
        error: (error, stackTrace) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // أيقونة الخطأ
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              // رسالة الخطأ
              Text(
                'Error loading product',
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
                  ref.invalidate(productProvider(productId));
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// محتوى تفاصيل المنتج
/// يعرض جميع تفاصيل المنتج مع إمكانية إضافته للسلة
class ProductDetailContent extends StatefulWidget {
  final Product product; // بيانات المنتج
  final VoidCallback onAddToCart; // دالة إضافة للسلة

  const ProductDetailContent({
    super.key,
    required this.product,
    required this.onAddToCart,
  });

  @override
  State<ProductDetailContent> createState() => _ProductDetailContentState();
}

class _ProductDetailContentState extends State<ProductDetailContent> {
  int _selectedImageIndex = 0; // فهرس الصورة المحددة
  int _quantity = 1; // الكمية المحددة

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        // شريط التطبيق مع الصور
        SliverAppBar(
          expandedHeight: 300, // ارتفاع الشريط الممدود
          pinned: true, // تثبيت الشريط
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(
              fit: StackFit.expand,
              children: [
                // عرض الصور في صفحة
                PageView.builder(
                  onPageChanged: (index) {
                    setState(() {
                      _selectedImageIndex = index;
                    });
                  },
                  itemCount: widget.product.images.length,
                  itemBuilder: (context, index) {
                    return Image.network(
                      widget.product.images[index],
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[300],
                          child: const Icon(
                            Icons.image_not_supported,
                            size: 64,
                            color: Colors.grey,
                          ),
                        );
                      },
                    );
                  },
                ),
                // علامة الخصم
                if (widget.product.discountPercentage > 0)
                  Positioned(
                    top: 16,
                    left: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '-${widget.product.discountPercentage.toInt()}% OFF',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                // مؤشرات الصور
                Positioned(
                  bottom: 16,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      widget.product.images.length,
                      (index) => Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _selectedImageIndex == index
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // تفاصيل المنتج
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // العنوان والماركة
                Text(
                  widget.product.title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.product.brand,
                  style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                ),
                const SizedBox(height: 16),

                // التقييم والمخزون
                Row(
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.star,
                          color: Colors.amber,
                          size: 20,
                        ), // أيقونة النجمة
                        const SizedBox(width: 4),
                        Text(
                          widget.product.rating.toString(), // رقم التقييم
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 24),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: widget.product.stock > 0
                            ? Colors.green.withValues(
                                alpha: 0.1,
                              ) // لون أخضر للمتوفر
                            : Colors.red.withValues(
                                alpha: 0.1,
                              ), // لون أحمر للنفاد
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        widget.product.stock > 0
                            ? '${widget.product.stock} in stock' // متوفر في المخزون
                            : 'Out of stock', // نفد من المخزون
                        style: TextStyle(
                          color: widget.product.stock > 0
                              ? Colors.green[700]
                              : Colors.red[700],
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // السعر
                Row(
                  children: [
                    Text(
                      '\$${widget.product.discountedPrice.toStringAsFixed(2)}', // السعر المخفض
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                    if (widget.product.discountPercentage > 0) ...[
                      const SizedBox(width: 16),
                      Text(
                        '\$${widget.product.price.toStringAsFixed(2)}', // السعر الأصلي
                        style: const TextStyle(
                          fontSize: 20,
                          decoration: TextDecoration.lineThrough, // خط مشطوب
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 24),

                // الوصف
                const Text(
                  'Description',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.product.description, // وصف المنتج
                  style: const TextStyle(fontSize: 16, height: 1.5),
                ),
                const SizedBox(height: 24),

                // منتقي الكمية
                const Text(
                  'Quantity',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    // زر تقليل الكمية
                    IconButton(
                      onPressed: _quantity > 1
                          ? () {
                              setState(() {
                                _quantity--; // تقليل الكمية
                              });
                            }
                          : null, // تعطيل الزر إذا كانت الكمية 1
                      icon: const Icon(Icons.remove),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.grey[200],
                      ),
                    ),
                    const SizedBox(width: 16),
                    // عرض الكمية الحالية
                    Text(
                      '$_quantity',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 16),
                    // زر زيادة الكمية
                    IconButton(
                      onPressed: _quantity < widget.product.stock
                          ? () {
                              setState(() {
                                _quantity++; // زيادة الكمية
                              });
                            }
                          : null, // تعطيل الزر إذا وصلت الكمية للمخزون المتاح
                      icon: const Icon(Icons.add),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.grey[200],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // زر إضافة للسلة
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: widget.product.stock > 0
                        ? () {
                            // إضافة المنتج للسلة بالكمية المحددة
                            for (int i = 0; i < _quantity; i++) {
                              widget.onAddToCart();
                            }
                          }
                        : null, // تعطيل الزر إذا نفد المخزون
                    icon: const Icon(Icons.shopping_cart), // أيقونة السلة
                    label: Text(
                      widget.product.stock > 0
                          ? 'Add to Cart ($_quantity)' // إضافة للسلة مع الكمية
                          : 'Out of Stock', // نفد من المخزون
                    ),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
