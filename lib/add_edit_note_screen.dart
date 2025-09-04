import 'package:flutter/material.dart';

import 'note_models.dart';

// شاشة إضافة أو تعديل الملاحظة
class AddEditNoteScreen extends StatefulWidget {
  final NoteModels? note; // الملاحظة المراد تعديلها (null للإضافة)

  const AddEditNoteScreen({super.key, this.note});

  @override
  State<AddEditNoteScreen> createState() => _AddEditNoteScreenState();
}

// حالة شاشة إضافة أو تعديل الملاحظة
class _AddEditNoteScreenState extends State<AddEditNoteScreen> {
  final _formKey =
      GlobalKey<FormState>(); // مفتاح النموذج للتحقق من صحة البيانات
  final _titleController = TextEditingController(); // متحكم عنوان الملاحظة
  final _contentController = TextEditingController(); // متحكم محتوى الملاحظة
  bool _isFavorite = false; // حالة المفضلة
  bool _isLoading = false; // حالة التحميل

  // دالة تهيئة الشاشة
  @override
  void initState() {
    super.initState();
    // إذا كانت هناك ملاحظة للتعديل، املأ الحقول
    if (widget.note != null) {
      _titleController.text = widget.note!.title;
      _contentController.text = widget.note!.content;
      _isFavorite = widget.note!.isFavorite;
    }
  }

  // دالة حفظ الملاحظة
  Future<void> _saveNote() async {
    // التحقق من صحة النموذج
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true; // تفعيل حالة التحميل
    });

    try {
      final now = DateTime.now(); // الوقت الحالي

      if (widget.note != null) {
        // تعديل ملاحظة موجودة
        final updatedNote = widget.note!.copyWith(
          title: _titleController.text.trim(),
          content: _contentController.text.trim(),
          isFavorite: _isFavorite,
          updatedAt: now,
        );
        NotesManager.updateNote(updatedNote);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تم تحديث الملاحظة بنجاح'), // رسالة نجاح التحديث
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        // إضافة ملاحظة جديدة
        final newNote = NoteModels(
          id: DateTime.now().millisecondsSinceEpoch.toString(), // معرف فريد
          title: _titleController.text.trim(),
          content: _contentController.text.trim(),
          isFavorite: _isFavorite,
          isDeleted: false,
          createdAt: now,
          updatedAt: now,
        );
        NotesManager.addNote(newNote);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تم إضافة الملاحظة بنجاح'), // رسالة نجاح الإضافة
              backgroundColor: Colors.green,
            ),
          );
        }
      }

      // العودة للشاشة السابقة
      if (mounted) {
        Navigator.of(context).pop(true); // إرجاع true للإشارة إلى نجاح العملية
      }
    } catch (e) {
      // في حالة حدوث خطأ
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('حدث خطأ: $e'), // رسالة الخطأ
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false; // إيقاف حالة التحميل
        });
      }
    }
  }

  // دالة إلغاء العملية
  void _cancel() {
    // التحقق من وجود تغييرات غير محفوظة
    if (_titleController.text.trim().isNotEmpty ||
        _contentController.text.trim().isNotEmpty) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('تأكيد الإلغاء'), // عنوان الحوار
            content: const Text(
              'هل تريد إلغاء التغييرات غير المحفوظة؟',
            ), // محتوى الحوار
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(), // إغلاق الحوار
                child: const Text('متابعة التحرير'), // نص المتابعة
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(); // إغلاق الحوار
                  Navigator.of(context).pop(); // العودة للشاشة السابقة
                },
                child: const Text(
                  'إلغاء',
                  style: TextStyle(color: Colors.red),
                ), // نص الإلغاء
              ),
            ],
          );
        },
      );
    } else {
      Navigator.of(context).pop(); // العودة للشاشة السابقة مباشرة
    }
  }

  // دالة بناء واجهة الشاشة
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // شريط العنوان العلوي
      appBar: AppBar(
        title: Text(
          widget.note != null ? 'تعديل الملاحظة' : 'إضافة ملاحظة جديدة',
        ), // عنوان الشاشة
        backgroundColor: Theme.of(
          context,
        ).colorScheme.inversePrimary, // لون الخلفية
        elevation: 2, // ارتفاع الشريط
        leading: IconButton(
          icon: const Icon(Icons.arrow_back), // أيقونة الرجوع
          onPressed: _cancel, // دالة الإلغاء
        ),
        actions: [
          // زر الحفظ
          TextButton(
            onPressed: _isLoading
                ? null
                : _saveNote, // تفعيل/إلغاء الزر حسب حالة التحميل
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ), // مؤشر التحميل
                  )
                : const Text(
                    'حفظ', // نص الزر
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
          ),
        ],
      ),
      // محتوى الشاشة
      body: Form(
        key: _formKey, // مفتاح النموذج
        child: Padding(
          padding: const EdgeInsets.all(16.0), // المسافات الداخلية
          child: Column(
            children: [
              // حقل عنوان الملاحظة
              TextFormField(
                controller: _titleController, // متحكم النص
                decoration: InputDecoration(
                  labelText: 'عنوان الملاحظة', // نص التسمية
                  hintText: 'أدخل عنوان الملاحظة هنا...', // نص التلميح
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12), // زوايا مدورة
                  ),
                  prefixIcon: const Icon(Icons.title), // أيقونة العنوان
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'يرجى إدخال عنوان للملاحظة'; // رسالة خطأ العنوان
                  }
                  if (value.trim().length < 3) {
                    return 'يجب أن يكون العنوان 3 أحرف على الأقل'; // رسالة خطأ طول العنوان
                  }
                  return null;
                },
                textInputAction: TextInputAction.next, // إجراء لوحة المفاتيح
              ),
              const SizedBox(height: 16), // مسافة
              // حقل محتوى الملاحظة
              Expanded(
                child: TextFormField(
                  controller: _contentController, // متحكم النص
                  decoration: InputDecoration(
                    labelText: 'محتوى الملاحظة', // نص التسمية
                    hintText: 'أدخل محتوى الملاحظة هنا...', // نص التلميح
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12), // زوايا مدورة
                    ),
                    prefixIcon: const Icon(Icons.note), // أيقونة المحتوى
                    alignLabelWithHint: true, // محاذاة التسمية مع المحتوى
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'يرجى إدخال محتوى للملاحظة'; // رسالة خطأ المحتوى
                    }
                    if (value.trim().length < 5) {
                      return 'يجب أن يكون المحتوى 5 أحرف على الأقل'; // رسالة خطأ طول المحتوى
                    }
                    return null;
                  },
                  maxLines: null, // عدد غير محدود من الأسطر
                  expands: true, // توسيع الحقل لملء المساحة المتاحة
                  textAlignVertical:
                      TextAlignVertical.top, // محاذاة النص من الأعلى
                ),
              ),
              const SizedBox(height: 16), // مسافة
              // خيار المفضلة
              Card(
                child: SwitchListTile(
                  title: const Text('إضافة للمفضلة'), // عنوان الخيار
                  subtitle: const Text(
                    'ستظهر هذه الملاحظة في قائمة المفضلة',
                  ), // وصف الخيار
                  value: _isFavorite, // قيمة الخيار
                  onChanged: (value) {
                    setState(() {
                      _isFavorite = value; // تحديث قيمة المفضلة
                    });
                  },
                  secondary: Icon(
                    _isFavorite
                        ? Icons.favorite
                        : Icons.favorite_border, // أيقونة المفضلة
                    color: _isFavorite
                        ? Colors.red
                        : Colors.grey, // لون الأيقونة
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // دالة تنظيف الموارد
  @override
  void dispose() {
    _titleController.dispose(); // تحرير متحكم العنوان
    _contentController.dispose(); // تحرير متحكم المحتوى
    super.dispose();
  }
}
