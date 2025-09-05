import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/providers/auth_providers.dart';
import '../models/order_model.dart';
import '../providers/order_providers.dart';

/// شاشة تاريخ الطلبات
/// تعرض جميع الطلبات السابقة للمستخدم
class OrderHistoryScreen extends ConsumerWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // الحصول على المستخدم الحالي
    final currentUser = ref.watch(currentUserProvider);

    // التحقق من تسجيل الدخول
    if (currentUser == null) {
      return const Center(child: Text('Please sign in to view orders'));
    }

    // مراقبة حالة الطلبات للمستخدم الحالي
    final ordersState = ref.watch(ordersProvider(currentUser.id));

    // تحميل الطلبات عند بدء تشغيل الشاشة
    ref.listen(ordersProvider(currentUser.id), (previous, next) {
      if (previous?.isLoading == true && next.hasValue) {
        // تم تحميل الطلبات بنجاح
      }
    });

    // تهيئة تحميل الطلبات
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ordersState = ref.read(ordersProvider(currentUser.id));
      if (ordersState.isLoading) {
        ref.read(ordersProvider(currentUser.id).notifier).loadOrders();
      }
    });

    return Scaffold(
      body: ordersState.when(
        data: (orders) {
          if (orders.isEmpty) {
            return const EmptyOrdersView(); // عرض شاشة الطلبات الفارغة
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length, // عدد الطلبات
            itemBuilder: (context, index) {
              final order = orders[index];
              return OrderCard(order: order); // بطاقة الطلب
            },
          );
        },
        loading: () =>
            const Center(child: CircularProgressIndicator()), // مؤشر التحميل
        error: (error, stackTrace) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.red,
              ), // أيقونة الخطأ
              const SizedBox(height: 16),
              Text(
                'Error loading orders', // رسالة خطأ تحميل الطلبات
                style: TextStyle(fontSize: 18, color: Colors.red[700]),
              ),
              const SizedBox(height: 8),
              Text(
                error.toString(), // تفاصيل الخطأ
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  // إعادة محاولة تحميل الطلبات
                  ref
                      .read(ordersProvider(currentUser.id).notifier)
                      .loadOrders();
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

/// شاشة الطلبات الفارغة
/// تعرض رسالة عندما لا توجد طلبات للمستخدم
class EmptyOrdersView extends StatelessWidget {
  const EmptyOrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // أيقونة السلة الفارغة
          const Icon(
            Icons.shopping_bag_outlined,
            size: 100,
            color: Colors.grey,
          ),
          const SizedBox(height: 24),
          // رسالة عدم وجود طلبات
          const Text(
            'No orders yet',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          // رسالة توضيحية
          const Text(
            'Your order history will appear here',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 32),
          // زر تصفح المنتجات
          ElevatedButton(
            onPressed: () =>
                Navigator.of(context).pop(), // العودة للصفحة السابقة
            child: const Text('Browse Products'),
          ),
        ],
      ),
    );
  }
}

/// بطاقة الطلب
/// تعرض معلومات الطلب مع إمكانية التوسع لعرض تفاصيل العناصر
class OrderCard extends StatefulWidget {
  final Order order;

  const OrderCard({super.key, required this.order});

  @override
  State<OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<OrderCard> {
  bool _isExpanded = false; // حالة التوسع/الطي

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: [
          // رأس الطلب
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth > 600) {
                // تخطيط الأجهزة اللوحية/سطح المكتب
                return ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _getStatusColor().withValues(
                        alpha: 0.1,
                      ), // لون خلفية حسب الحالة
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.receipt,
                      color: _getStatusColor(),
                    ), // أيقونة الإيصال
                  ),
                  title: Text(
                    'Order #${widget.order.id.substring(widget.order.id.length - 8)}', // رقم الطلب
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _formatDate(widget.order.orderDate), // تاريخ الطلب
                        style: const TextStyle(fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: _getStatusColor().withValues(
                            alpha: 0.1,
                          ), // لون خلفية الحالة
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          widget.order.status.toUpperCase(), // حالة الطلب
                          style: TextStyle(
                            color: _getStatusColor(),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '\$${widget.order.totalAmount.toStringAsFixed(2)}', // المبلغ الإجمالي
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.green,
                        ),
                      ),
                      Text(
                        '${widget.order.items.length} items', // عدد العناصر
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  onTap: () {
                    setState(() {
                      _isExpanded = !_isExpanded; // تبديل حالة التوسع
                    });
                  },
                );
              } else {
                // تخطيط الهواتف المحمولة
                return InkWell(
                  onTap: () {
                    setState(() {
                      _isExpanded = !_isExpanded; // تبديل حالة التوسع
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: _getStatusColor().withValues(
                                  alpha: 0.1,
                                ), // لون خلفية حسب الحالة
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.receipt, // أيقونة الإيصال
                                color: _getStatusColor(),
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Order #${widget.order.id.substring(widget.order.id.length - 8)}', // رقم الطلب
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _formatDate(
                                      widget.order.orderDate,
                                    ), // تاريخ الطلب
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '\$${widget.order.totalAmount.toStringAsFixed(2)}', // المبلغ الإجمالي
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: Colors.green,
                                  ),
                                ),
                                Text(
                                  '${widget.order.items.length} items', // عدد العناصر
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor().withValues(
                              alpha: 0.1,
                            ), // لون خلفية الحالة
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            widget.order.status.toUpperCase(), // حالة الطلب
                            style: TextStyle(
                              color: _getStatusColor(),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }
            },
          ),

          // عناصر الطلب (قابلة للتوسع)
          if (_isExpanded)
            Container(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(), // خط فاصل
                  const SizedBox(height: 8),
                  const Text(
                    'Order Items', // عناصر الطلب
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  ...widget.order.items.map(
                    (item) => OrderItemTile(item: item), // بطاقة عنصر الطلب
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// الحصول على لون الحالة
  /// يعيد لون مختلف حسب حالة الطلب
  Color _getStatusColor() {
    switch (widget.order.status.toLowerCase()) {
      case 'completed': // مكتمل
        return Colors.green;
      case 'pending': // في الانتظار
        return Colors.orange;
      case 'cancelled': // ملغي
        return Colors.red;
      default: // افتراضي
        return Colors.blue;
    }
  }

  /// تنسيق التاريخ
  /// يعيد التاريخ بصيغة مقروءة
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} at ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}

/// بطاقة عنصر الطلب
/// تعرض تفاصيل عنصر واحد من الطلب
class OrderItemTile extends StatelessWidget {
  final OrderItem item;

  const OrderItemTile({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          // صورة المنتج
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Image.network(
              item.productThumbnail, // صورة المنتج المصغرة
              width: 40,
              height: 40,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                // عرض أيقونة بديلة عند فشل تحميل الصورة
                return Container(
                  width: 40,
                  height: 40,
                  color: Colors.grey[300],
                  child: const Icon(
                    Icons.image_not_supported, // أيقونة عدم دعم الصورة
                    color: Colors.grey,
                    size: 20,
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 12),

          // تفاصيل المنتج
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productTitle, // عنوان المنتج
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis, // قطع النص الطويل
                ),
                const SizedBox(height: 2),
                Text(
                  'Qty: ${item.quantity}', // الكمية
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),

          // السعر
          Text(
            '\$${item.totalPrice.toStringAsFixed(2)}', // السعر الإجمالي للعنصر
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
