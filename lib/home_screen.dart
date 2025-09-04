import 'package:flutter/material.dart';

import 'add_edit_note_screen.dart';
import 'note_models.dart';

// شاشة الملاحظات الرئيسية
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

// حالة شاشة الملاحظات الرئيسية
class _HomeScreenState extends State<HomeScreen> {
  List<NoteModels> _notes = []; // قائمة الملاحظات
  final TextEditingController _searchController =
      TextEditingController(); // متحكم حقل البحث
  String _searchQuery = ''; // نص البحث الحالي

  // دالة تهيئة الشاشة
  @override
  void initState() {
    super.initState();
    _loadNotes(); // تحميل الملاحظات عند بدء الشاشة
  }

  // دالة تحميل الملاحظات
  void _loadNotes() {
    setState(() {
      _notes = NotesManager.getActiveNotes(); // الحصول على الملاحظات النشطة
    });
  }

  // دالة البحث في الملاحظات
  void _searchNotes(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _notes =
            NotesManager.getActiveNotes(); // عرض جميع الملاحظات إذا كان البحث فارغ
      } else {
        _notes = NotesManager.getActiveNotes()
            .where(
              (note) =>
                  note.title.toLowerCase().contains(query.toLowerCase()) ||
                  note.content.toLowerCase().contains(query.toLowerCase()),
            )
            .toList(); // تصفية الملاحظات حسب نص البحث
      }
    });
  }

  // دالة حذف ملاحظة
  void _deleteNote(String noteId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('تأكيد الحذف'), // عنوان الحوار
          content: const Text(
            'هل أنت متأكد من حذف هذه الملاحظة؟',
          ), // محتوى الحوار
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(), // إغلاق الحوار
              child: const Text('إلغاء'), // نص الإلغاء
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  NotesManager.deleteNote(noteId); // حذف الملاحظة
                  _loadNotes(); // إعادة تحميل القائمة
                });
                Navigator.of(context).pop(); // إغلاق الحوار
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('تم حذف الملاحظة'), // رسالة تأكيد الحذف
                    duration: Duration(seconds: 2),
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

  // دالة تغيير حالة المفضلة
  void _toggleFavorite(String noteId) {
    setState(() {
      NotesManager.toggleFavorite(noteId); // تغيير حالة المفضلة
      _loadNotes(); // إعادة تحميل القائمة
    });
  }

  // دالة تنسيق التاريخ
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}'; // تنسيق التاريخ
  }

  // دالة فتح شاشة إضافة ملاحظة جديدة
  Future<void> _addNewNote() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) =>
            const AddEditNoteScreen(), // شاشة إضافة ملاحظة جديدة
      ),
    );

    // إذا تم حفظ الملاحظة بنجاح، أعد تحميل القائمة
    if (result == true) {
      _loadNotes();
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
      _loadNotes();
    }
  }

  // دالة بناء واجهة الشاشة
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // شريط العنوان العلوي
      appBar: AppBar(
        title: const Text('ملاحظاتي'), // عنوان الشاشة
        backgroundColor: Theme.of(
          context,
        ).colorScheme.inversePrimary, // لون الخلفية
        elevation: 2, // ارتفاع الشريط
      ),
      // محتوى الشاشة
      body: Column(
        children: [
          // شريط البحث
          Padding(
            padding: const EdgeInsets.all(16.0), // المسافات الداخلية
            child: TextField(
              controller: _searchController, // متحكم النص
              onChanged: _searchNotes, // دالة البحث عند تغيير النص
              decoration: InputDecoration(
                hintText: 'ابحث في الملاحظات...', // نص التلميح
                prefixIcon: const Icon(Icons.search), // أيقونة البحث
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12), // زوايا مدورة
                ),
                filled: true, // ملء الخلفية
                fillColor: Colors.grey[100], // لون الخلفية
              ),
            ),
          ),
          // قائمة الملاحظات
          Expanded(
            child: _notes.isEmpty
                ? _buildEmptyState() // عرض حالة فارغة إذا لم توجد ملاحظات
                : ListView.builder(
                    itemCount: _notes.length, // عدد العناصر
                    itemBuilder: (context, index) {
                      final note = _notes[index]; // الملاحظة الحالية
                      return _buildNoteCard(note); // بناء بطاقة الملاحظة
                    },
                  ),
          ),
        ],
      ),
      // زر إضافة ملاحظة جديدة
      floatingActionButton: FloatingActionButton(
        onPressed: _addNewNote, // دالة إضافة ملاحظة جديدة
        tooltip: 'إضافة ملاحظة جديدة', // نص التلميح
        child: const Icon(Icons.add), // أيقونة الإضافة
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
            Icons.note_add, // أيقونة الملاحظة
            size: 80, // حجم الأيقونة
            color: Colors.grey[400], // لون الأيقونة
          ),
          const SizedBox(height: 16), // مسافة
          Text(
            _searchQuery.isEmpty ? 'لا توجد ملاحظات' : 'لا توجد نتائج للبحث',
            style: TextStyle(
              fontSize: 18, // حجم الخط
              color: Colors.grey[600], // لون النص
            ),
          ),
          const SizedBox(height: 8), // مسافة
          Text(
            _searchQuery.isEmpty
                ? 'اضغط على + لإضافة ملاحظة جديدة'
                : 'جرب البحث بكلمات مختلفة',
            style: TextStyle(
              fontSize: 14, // حجم الخط
              color: Colors.grey[500], // لون النص
            ),
          ),
        ],
      ),
    );
  }

  // دالة بناء بطاقة الملاحظة
  Widget _buildNoteCard(NoteModels note) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ), // المسافات
      elevation: 2, // ارتفاع البطاقة
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12), // زوايا مدورة
      ),
      child: ListTile(
        // محتوى البطاقة
        title: Text(
          note.title, // عنوان الملاحظة
          style: const TextStyle(
            fontWeight: FontWeight.bold, // خط عريض
            fontSize: 16, // حجم الخط
          ),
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
            Text(
              'آخر تحديث: ${_formatDate(note.updatedAt)}', // تاريخ آخر تحديث
              style: TextStyle(
                color: Colors.grey[500], // لون النص
                fontSize: 12, // حجم الخط
              ),
            ),
          ],
        ),
        // أيقونة المفضلة
        leading: IconButton(
          icon: Icon(
            note.isFavorite
                ? Icons.favorite
                : Icons.favorite_border, // أيقونة المفضلة
            color: note.isFavorite ? Colors.red : Colors.grey, // لون الأيقونة
          ),
          onPressed: () => _toggleFavorite(note.id), // دالة تغيير المفضلة
          tooltip: note.isFavorite
              ? 'إزالة من المفضلة'
              : 'إضافة للمفضلة', // نص التلميح
        ),
        // قائمة الإجراءات
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'delete') {
              _deleteNote(note.id); // حذف الملاحظة
            }
          },
          itemBuilder: (context) => [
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

  // دالة تنظيف الموارد
  @override
  void dispose() {
    _searchController.dispose(); // تحرير متحكم النص
    super.dispose();
  }
}
