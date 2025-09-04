import 'package:flutter/material.dart';

import 'add_edit_note_screen.dart';
import 'note_models.dart';

// شاشة سلة المهملات
class RecycleBinScreen extends StatefulWidget {
  const RecycleBinScreen({super.key});

  @override
  State<RecycleBinScreen> createState() => _RecycleBinScreenState();
}

// حالة شاشة سلة المهملات
class _RecycleBinScreenState extends State<RecycleBinScreen> {
  List<NoteModels> _deletedNotes = []; // قائمة الملاحظات المحذوفة

  // دالة تهيئة الشاشة
  @override
  void initState() {
    super.initState();
    _loadDeletedNotes(); // تحميل الملاحظات المحذوفة عند بدء الشاشة
  }

  // دالة تحميل الملاحظات المحذوفة
  void _loadDeletedNotes() {
    setState(() {
      _deletedNotes =
          NotesManager.getDeletedNotes(); // الحصول على الملاحظات المحذوفة
    });
  }

  // دالة استعادة ملاحظة
  void _restoreNote(String noteId) {
    setState(() {
      NotesManager.restoreNote(noteId); // استعادة الملاحظة
      _loadDeletedNotes(); // إعادة تحميل القائمة
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم استعادة الملاحظة'), // رسالة تأكيد الاستعادة
        duration: Duration(seconds: 2),
      ),
    );
  }

  // دالة حذف نهائي
  void _permanentDeleteNote(String noteId) {
    setState(() {
      NotesManager.permanentDeleteNote(noteId); // حذف نهائي
      _loadDeletedNotes(); // إعادة تحميل القائمة
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم حذف الملاحظة نهائياً'), // رسالة تأكيد الحذف النهائي
        duration: Duration(seconds: 2),
      ),
    );
  }

  // دالة حذف جميع الملاحظات نهائياً
  void _permanentDeleteAllNotes() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('تأكيد الحذف'), // عنوان الحوار
          content: const Text(
            'هل أنت متأكد من حذف جميع الملاحظات نهائياً؟',
          ), // محتوى الحوار
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(), // إغلاق الحوار
              child: const Text('إلغاء'), // نص الإلغاء
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  for (var note in _deletedNotes) {
                    NotesManager.permanentDeleteNote(
                      note.id,
                    ); // حذف جميع الملاحظات
                  }
                  _loadDeletedNotes(); // إعادة تحميل القائمة
                });
                Navigator.of(context).pop(); // إغلاق الحوار
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'تم حذف جميع الملاحظات نهائياً',
                    ), // رسالة تأكيد
                  ),
                );
              },
              child: const Text(
                'حذف',
                style: TextStyle(color: Colors.red),
              ), // نص الحذف
            ),
          ],
        );
      },
    );
  }

  // دالة حساب مدة الحذف
  String _getDeletedDuration(DateTime deletedAt) {
    final now = DateTime.now();
    final difference = now.difference(deletedAt);

    if (difference.inDays > 0) {
      return 'منذ ${difference.inDays} يوم'; // منذ X يوم
    } else if (difference.inHours > 0) {
      return 'منذ ${difference.inHours} ساعة'; // منذ X ساعة
    } else if (difference.inMinutes > 0) {
      return 'منذ ${difference.inMinutes} دقيقة'; // منذ X دقيقة
    } else {
      return 'الآن'; // الآن
    }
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
      _loadDeletedNotes();
    }
  }

  // دالة بناء واجهة الشاشة
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // شريط العنوان العلوي
      appBar: AppBar(
        title: const Text('سلة المهملات'), // عنوان الشاشة
        backgroundColor: Colors.grey[100], // لون خلفية رمادي فاتح
        elevation: 2, // ارتفاع الشريط
        iconTheme: const IconThemeData(color: Colors.grey), // لون الأيقونات
        actions: [
          // زر حذف جميع الملاحظات
          if (_deletedNotes.isNotEmpty)
            IconButton(
              onPressed: _permanentDeleteAllNotes, // دالة حذف جميع الملاحظات
              icon: const Icon(Icons.delete_forever), // أيقونة الحذف النهائي
              tooltip: 'حذف جميع الملاحظات نهائياً', // نص التلميح
            ),
        ],
      ),
      // محتوى الشاشة
      body: _deletedNotes.isEmpty
          ? _buildEmptyState() // عرض حالة فارغة إذا لم توجد ملاحظات محذوفة
          : ListView.builder(
              itemCount: _deletedNotes.length, // عدد العناصر
              itemBuilder: (context, index) {
                final note = _deletedNotes[index]; // الملاحظة الحالية
                return _buildDeletedNoteCard(
                  note,
                ); // بناء بطاقة الملاحظة المحذوفة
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
            Icons.delete_outline, // أيقونة سلة المهملات الفارغة
            size: 80, // حجم الأيقونة
            color: Colors.grey[400], // لون الأيقونة
          ),
          const SizedBox(height: 16), // مسافة
          Text(
            'سلة المهملات فارغة', // نص الحالة الفارغة
            style: TextStyle(
              fontSize: 18, // حجم الخط
              color: Colors.grey[600], // لون النص
            ),
          ),
          const SizedBox(height: 8), // مسافة
          Text(
            'الملاحظات المحذوفة ستظهر هنا', // نص التوجيه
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

  // دالة بناء بطاقة الملاحظة المحذوفة
  Widget _buildDeletedNoteCard(NoteModels note) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ), // المسافات
      elevation: 1, // ارتفاع البطاقة
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12), // زوايا مدورة
        side: BorderSide(color: Colors.grey[300]!, width: 1), // حدود رمادية
      ),
      child: ListTile(
        // محتوى البطاقة
        title: Row(
          children: [
            Icon(
              Icons.delete, // أيقونة الحذف
              color: Colors.grey[600], // لون رمادي
              size: 20, // حجم الأيقونة
            ),
            const SizedBox(width: 8), // مسافة
            Expanded(
              child: Text(
                note.title, // عنوان الملاحظة
                style: TextStyle(
                  fontWeight: FontWeight.bold, // خط عريض
                  fontSize: 16, // حجم الخط
                  color: Colors.grey[700], // لون النص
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
                  Icons.schedule, // أيقونة الجدولة
                  size: 14, // حجم الأيقونة
                  color: Colors.grey[500], // لون الأيقونة
                ),
                const SizedBox(width: 4), // مسافة صغيرة
                Text(
                  'محذوفة ${_getDeletedDuration(note.updatedAt)}', // مدة الحذف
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
            if (value == 'restore') {
              _restoreNote(note.id); // استعادة الملاحظة
            } else if (value == 'permanent_delete') {
              _permanentDeleteNote(note.id); // حذف نهائي
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'restore',
              child: Row(
                children: [
                  Icon(Icons.restore, color: Colors.green), // أيقونة الاستعادة
                  SizedBox(width: 8), // مسافة
                  Text('استعادة'), // نص الاستعادة
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'permanent_delete',
              child: Row(
                children: [
                  Icon(
                    Icons.delete_forever,
                    color: Colors.red,
                  ), // أيقونة الحذف النهائي
                  SizedBox(width: 8), // مسافة
                  Text('حذف نهائياً'), // نص الحذف النهائي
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
