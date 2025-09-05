import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/providers/auth_providers.dart';
import '../../features/cart/providers/cart_providers.dart';

/// شاشة التنقل الرئيسية
/// تحتوي على شريط التنقل السفلي مع عداد السلة
class MainNavigationScreen extends ConsumerWidget {
  final Widget child; // المحتوى المعروض

  const MainNavigationScreen({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // مراقبة عدد عناصر السلة لعرض العداد
    final cartItemCount = ref.watch(cartItemCountFromStateProvider);

    return Scaffold(
      body: child, // المحتوى الرئيسي للشاشة
      bottomNavigationBar: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth > 600) {
            // شاشات الأجهزة اللوحية/سطح المكتب - استخدام التنقل السفلي
            return BottomNavigationBar(
              type: BottomNavigationBarType.fixed,
              currentIndex: _getCurrentIndex(context), // الفهرس الحالي
              onTap: (index) => _onTap(context, index), // معالج النقر
              items: [
                // عنصر المنتجات
                const BottomNavigationBarItem(
                  icon: Icon(Icons.home),
                  label: 'Products',
                ),
                // عنصر السلة مع عداد العناصر
                BottomNavigationBarItem(
                  icon: Stack(
                    children: [
                      const Icon(Icons.shopping_cart), // أيقونة السلة
                      if (cartItemCount > 0) // عرض العداد إذا كان هناك عناصر
                        Positioned(
                          right: 0,
                          top: 0,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: Colors.red, // لون العداد
                              borderRadius: BorderRadius.circular(10),
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 16,
                              minHeight: 16,
                            ),
                            child: Text(
                              '$cartItemCount', // عدد العناصر
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                    ],
                  ),
                  label: 'Cart',
                ),
                // عنصر الطلبات
                const BottomNavigationBarItem(
                  icon: Icon(Icons.history),
                  label: 'Orders',
                ),
              ],
            );
          } else {
            // الهواتف المحمولة - استخدام التنقل السفلي
            return BottomNavigationBar(
              type: BottomNavigationBarType.fixed,
              currentIndex: _getCurrentIndex(context), // الفهرس الحالي
              onTap: (index) => _onTap(context, index), // معالج النقر
              items: [
                // عنصر المنتجات
                const BottomNavigationBarItem(
                  icon: Icon(Icons.home),
                  label: 'Products',
                ),
                // عنصر السلة مع عداد العناصر
                BottomNavigationBarItem(
                  icon: Stack(
                    children: [
                      const Icon(Icons.shopping_cart), // أيقونة السلة
                      if (cartItemCount > 0) // عرض العداد إذا كان هناك عناصر
                        Positioned(
                          right: 0,
                          top: 0,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: Colors.red, // لون العداد
                              borderRadius: BorderRadius.circular(10),
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 16,
                              minHeight: 16,
                            ),
                            child: Text(
                              '$cartItemCount', // عدد العناصر
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                    ],
                  ),
                  label: 'Cart',
                ),
                // عنصر الطلبات
                const BottomNavigationBarItem(
                  icon: Icon(Icons.history),
                  label: 'Orders',
                ),
              ],
            );
          }
        },
      ),
      appBar: AppBar(
        title: const Text('E-Commerce App'), // عنوان التطبيق
        actions: [
          // زر تسجيل الخروج
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _showLogoutDialog(context, ref),
          ),
        ],
      ),
    );
  }

  /// تحديد الفهرس الحالي حسب المسار
  int _getCurrentIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    switch (location) {
      case '/': // الصفحة الرئيسية
        return 0;
      case '/cart': // صفحة السلة
        return 1;
      case '/orders': // صفحة الطلبات
        return 2;
      default:
        return 0; // افتراضياً الصفحة الرئيسية
    }
  }

  /// معالج النقر على عناصر التنقل
  void _onTap(BuildContext context, int index) {
    switch (index) {
      case 0: // المنتجات
        context.go('/');
        break;
      case 1: // السلة
        context.go('/cart');
        break;
      case 2: // الطلبات
        context.go('/orders');
        break;
    }
  }

  /// عرض نافذة تأكيد تسجيل الخروج
  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'), // عنوان النافذة
        content: const Text(
          'Are you sure you want to logout?',
        ), // رسالة التأكيد
        actions: [
          // زر الإلغاء
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          // زر تسجيل الخروج
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // إغلاق النافذة
              ref.read(authNotifierProvider.notifier).signOut(); // تسجيل الخروج
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}
