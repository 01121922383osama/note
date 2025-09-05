import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'firebase_options.dart';

/// نقطة دخول التطبيق الرئيسية
/// تهيئة Firebase وتشغيل التطبيق مع Riverpod
void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // تهيئة Flutter
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  ); // تهيئة Firebase
  runApp(const ProviderScope(child: MyApp())); // تشغيل التطبيق مع Riverpod
}

/// التطبيق الرئيسي
/// يحتوي على إعدادات التطبيق والثيم والتنقل
class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // الحصول على موجه التنقل من مزود الحالة
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'E-Commerce App', // عنوان التطبيق
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
        ), // نظام الألوان
        useMaterial3: true, // استخدام Material 3
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
        ), // ثيم شريط التطبيق
        elevatedButtonTheme: ElevatedButtonThemeData(
          // ثيم الأزرار المرتفعة
          style: ElevatedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        cardTheme: CardThemeData(
          // ثيم البطاقات
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      routerConfig: router, // إعدادات التنقل
      debugShowCheckedModeBanner: false, // إخفاء شعار التطوير
    );
  }
}
