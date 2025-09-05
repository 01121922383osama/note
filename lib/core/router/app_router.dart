import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/providers/auth_providers.dart';
import '../../features/auth/views/sign_in_screen.dart';
import '../../features/auth/views/sign_up_screen.dart';
import '../../features/cart/views/cart_screen.dart';
import '../../features/orders/views/order_history_screen.dart';
import '../../features/products/views/product_detail_screen.dart';
import '../../features/products/views/product_list_screen.dart';
import '../widgets/main_navigation_screen.dart';

/// مزود موجه التنقل
/// يحتوي على إعدادات التنقل وإعادة التوجيه
final routerProvider = Provider<GoRouter>((ref) {
  // مراقبة حالة المصادقة
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/signin', // المسار الافتراضي
    redirect: (context, state) {
      final isLoggedIn = authState.value != null; // التحقق من تسجيل الدخول
      final isSigningIn =
          state.matchedLocation == '/signin' ||
          state.matchedLocation == '/signup'; // التحقق من صفحات المصادقة

      // إعادة توجيه المستخدم غير المسجل إلى صفحة تسجيل الدخول
      if (!isLoggedIn && !isSigningIn) {
        return '/signin';
      }

      // إعادة توجيه المستخدم المسجل من صفحات المصادقة إلى الصفحة الرئيسية
      if (isLoggedIn && isSigningIn) {
        return '/';
      }

      return null; // لا توجد إعادة توجيه
    },
    routes: [
      // مسارات المصادقة
      GoRoute(
        path: '/signin',
        name: 'signin',
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: '/signup',
        name: 'signup',
        builder: (context, state) => const SignUpScreen(),
      ),

      // المسارات الرئيسية للتطبيق
      ShellRoute(
        builder: (context, state, child) => MainNavigationScreen(child: child),
        routes: [
          // الصفحة الرئيسية - قائمة المنتجات
          GoRoute(
            path: '/',
            name: 'home',
            builder: (context, state) => const ProductListScreen(),
          ),
          // صفحة تفاصيل المنتج
          GoRoute(
            path: '/product/:id',
            name: 'product-detail',
            builder: (context, state) {
              final productId = int.parse(state.pathParameters['id']!);
              return ProductDetailScreen(productId: productId);
            },
          ),
          // صفحة السلة
          GoRoute(
            path: '/cart',
            name: 'cart',
            builder: (context, state) => const CartScreen(),
          ),
          // صفحة تاريخ الطلبات
          GoRoute(
            path: '/orders',
            name: 'orders',
            builder: (context, state) => const OrderHistoryScreen(),
          ),
        ],
      ),
    ],
  );
});
