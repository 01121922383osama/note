import 'package:flutter/material.dart';

import 'favorite_screen.dart';
import 'home_screen.dart';
import 'recycle_bin_screen.dart';

// الدالة الرئيسية لتشغيل التطبيق
void main() {
  runApp(const MyApp());
}

// الكلاس الرئيسي للتطبيق
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // دالة بناء واجهة التطبيق الرئيسية
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'تطبيق الملاحظات', // عنوان التطبيق
      theme: ThemeData(
        // إعدادات الألوان والثيم
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true, // استخدام Material Design 3
      ),
      home: const MainScreen(), // الشاشة الرئيسية
      debugShowCheckedModeBanner: false, // إخفاء شعار التطوير
    );
  }
}

// الشاشة الرئيسية التي تحتوي على التابز
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

// حالة الشاشة الرئيسية
class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0; // فهرس التاب الحالي

  // قائمة الشاشات المختلفة
  final List<Widget> _screens = [
    const HomeScreen(), // شاشة الملاحظات الرئيسية
    const FavoriteScreen(), // شاشة الملاحظات المفضلة
    const RecycleBinScreen(), // شاشة سلة المهملات
  ];

  // دالة بناء واجهة الشاشة الرئيسية
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // الشاشة المحددة حسب التاب المختار
      body: _screens[_currentIndex],
      // شريط التنقل السفلي
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex, // التاب النشط حالياً
        onTap: (index) {
          // دالة تغيير التاب عند النقر عليه
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed, // نوع شريط التنقل
        items: const [
          // عناصر شريط التنقل
          BottomNavigationBarItem(
            icon: Icon(Icons.home), // أيقونة المنزل
            label: 'الرئيسية', // نص التاب
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite), // أيقونة المفضلة
            label: 'المفضلة', // نص التاب
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.delete), // أيقونة الحذف
            label: 'سلة المهملات', // نص التاب
          ),
        ],
      ),
    );
  }
}
