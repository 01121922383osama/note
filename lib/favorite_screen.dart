import 'package:flutter/material.dart';

import 'add_edit_note_screen.dart';
import 'note_models.dart';

// شاشة الملاحظات المفضلة
class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

// حالة شاشة الملاحظات المفضلة
class _FavoriteScreenState extends State<FavoriteScreen> {
  List<NoteModels> _favoriteNotes = []; // قائمة الملاحظات المفضلة

  // دالة تهيئة الشاشة
  @override
  void initState() {
    super.initState();
    _loadFavoriteNotes(); // تحميل الملاحظات المفضلة عند بدء الشاشة
  }

  // دالة تحميل الملاحظات المفضلة
  void _loadFavoriteNotes() {
    setState(() {
      _favoriteNotes =
          NotesManager.getFavoriteNotes(); // الحصول على الملاحظات المفضلة
    });
  }

  // دالة إزالة من المفضلة
  void _removeFromFavorites(String noteId) {
    setState(() {
      NotesManager.toggleFavorite(noteId); // تغيير حالة المفضلة
      _loadFavoriteNotes(); // إعادة تحميل القائمة
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم إزالة الملاحظة من المفضلة'), // رسالة تأكيد الإزالة
        duration: Duration(seconds: 2),
      ),
    );
  }

  // دالة حذف ملاحظة
  void _deleteNote(String noteId) {
    setState(() {
      NotesManager.deleteNote(noteId); // حذف الملاحظة
      _loadFavoriteNotes(); // إعادة تحميل القائمة
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم حذف الملاحظة'), // رسالة تأكيد الحذف
        duration: Duration(seconds: 2),
      ),
    );
  }

  // دالة تنسيق التاريخ
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}'; // تنسيق التاريخ
  }

  // دالة فتح شاشة تعديل ملاحظة
  Future<void> _editNote(NoteModels note) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) =>
            AddEditNoteScreen(note: note), // شاشة تعديل الملاحظة
      ),
    );

    // إذا تم حفظ التعديلات بنجاح، أعد تحميل القائمة
    if (result == true) {
      _loadFavoriteNotes();
    }
  }

  // دالة بناء واجهة الشاشة
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // شريط العنوان العلوي
      appBar: AppBar(
        title: const Text('المفضلة'), // عنوان الشاشة
        backgroundColor: Colors.red[50], // لون خلفية أحمر فاتح
        elevation: 2, // ارتفاع الشريط
        iconTheme: const IconThemeData(color: Colors.red), // لون الأيقونات
      ),
      // محتوى الشاشة
      body: _favoriteNotes.isEmpty
          ? _buildEmptyState() // عرض حالة فارغة إذا لم توجد ملاحظات مفضلة
          : ListView.builder(
              itemCount: _favoriteNotes.length, // عدد العناصر
              itemBuilder: (context, index) {
                final note = _favoriteNotes[index]; // الملاحظة الحالية
                return _buildFavoriteNoteCard(
                  note,
                ); // بناء بطاقة الملاحظة المفضلة
              },
            ),
    );
  }

  // دالة بناء حالة فارغة
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center, // توسيط عمودي
        children: [
          Icon(
            Icons.favorite_border, // أيقونة القلب الفارغ
            size: 80, // حجم الأيقونة
            color: Colors.grey[400], // لون الأيقونة
          ),
          const SizedBox(height: 16), // مسافة
          Text(
            'لا توجد ملاحظات مفضلة', // نص الحالة الفارغة
            style: TextStyle(
              fontSize: 18, // حجم الخط
              color: Colors.grey[600], // لون النص
            ),
          ),
          const SizedBox(height: 8), // مسافة
          Text(
            'اضغط على القلب في أي ملاحظة لإضافتها للمفضلة', // نص التوجيه
            style: TextStyle(
              fontSize: 14, // حجم الخط
              color: Colors.grey[500], // لون النص
            ),
            textAlign: TextAlign.center, // محاذاة النص في الوسط
          ),
        ],
      ),
    );
  }

  // دالة بناء بطاقة الملاحظة المفضلة
  Widget _buildFavoriteNoteCard(NoteModels note) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ), // المسافات
      elevation: 3, // ارتفاع البطاقة
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12), // زوايا مدورة
        side: BorderSide(color: Colors.red[100]!, width: 1), // حدود حمراء فاتحة
      ),
      child: ListTile(
        // محتوى البطاقة
        title: Row(
          children: [
            Icon(
              Icons.favorite, // أيقونة القلب المملوء
              color: Colors.red, // لون أحمر
              size: 20, // حجم الأيقونة
            ),
            const SizedBox(width: 8), // مسافة
            Expanded(
              child: Text(
                note.title, // عنوان الملاحظة
                style: const TextStyle(
                  fontWeight: FontWeight.bold, // خط عريض
                  fontSize: 16, // حجم الخط
                ),
              ),
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start, // محاذاة لليسار
          children: [
            const SizedBox(height: 4), // مسافة صغيرة
            Text(
              note.content, // محتوى الملاحظة
              maxLines: 2, // عدد الأسطر الأقصى
              overflow: TextOverflow.ellipsis, // تقصير النص الطويل
              style: TextStyle(
                color: Colors.grey[600], // لون النص
                fontSize: 14, // حجم الخط
              ),
            ),
            const SizedBox(height: 4), // مسافة صغيرة
            Row(
              children: [
                Icon(
                  Icons.access_time, // أيقونة الوقت
                  size: 14, // حجم الأيقونة
                  color: Colors.grey[500], // لون الأيقونة
                ),
                const SizedBox(width: 4), // مسافة صغيرة
                Text(
                  'آخر تحديث: ${_formatDate(note.updatedAt)}', // تاريخ آخر تحديث
                  style: TextStyle(
                    color: Colors.grey[500], // لون النص
                    fontSize: 12, // حجم الخط
                  ),
                ),
              ],
            ),
          ],
        ),
        // قائمة الإجراءات
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'remove_favorite') {
              _removeFromFavorites(note.id); // إزالة من المفضلة
            } else if (value == 'delete') {
              _deleteNote(note.id); // حذف الملاحظة
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'remove_favorite',
              child: Row(
                children: [
                  Icon(
                    Icons.favorite_border,
                    color: Colors.red,
                  ), // أيقونة إزالة المفضلة
                  SizedBox(width: 8), // مسافة
                  Text('إزالة من المفضلة'), // نص الإزالة
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, color: Colors.red), // أيقونة الحذف
                  SizedBox(width: 8), // مسافة
                  Text('حذف'), // نص الحذف
                ],
              ),
            ),
          ],
        ),
        // دالة النقر على البطاقة
        onTap: () => _editNote(note), // فتح شاشة تعديل الملاحظة
      ),
    );
  }
}
