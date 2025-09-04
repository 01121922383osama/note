// نموذج بيانات الملاحظة
class NoteModels {
  final String id; // معرف فريد للملاحظة
  final String title; // عنوان الملاحظة
  final String content; // محتوى الملاحظة
  final bool isFavorite; // هل الملاحظة مفضلة أم لا
  final bool isDeleted; // هل الملاحظة محذوفة أم لا
  final DateTime createdAt; // تاريخ إنشاء الملاحظة
  final DateTime updatedAt; // تاريخ آخر تحديث للملاحظة

  // منشئ الكلاس
  NoteModels({
    required this.id,
    required this.title,
    required this.content,
    required this.isFavorite,
    required this.isDeleted,
    required this.createdAt,
    required this.updatedAt,
  });

  // دالة لإنشاء كائن من JSON
  factory NoteModels.fromJson(Map<String, dynamic> json) {
    return NoteModels(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      isFavorite: json['isFavorite'],
      isDeleted: json['isDeleted'],
      createdAt: DateTime.parse(json['createdAt']), // تحويل النص إلى تاريخ
      updatedAt: DateTime.parse(json['updatedAt']), // تحويل النص إلى تاريخ
    );
  }

  // دالة لتحويل الكائن إلى JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'isFavorite': isFavorite,
      'isDeleted': isDeleted,
      'createdAt': createdAt.toIso8601String(), // تحويل التاريخ إلى نص
      'updatedAt': updatedAt.toIso8601String(), // تحويل التاريخ إلى نص
    };
  }

  // دالة لإنشاء نسخة من الملاحظة مع تعديل بعض الخصائص
  NoteModels copyWith({
    String? id,
    String? title,
    String? content,
    bool? isFavorite,
    bool? isDeleted,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return NoteModels(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      isFavorite: isFavorite ?? this.isFavorite,
      isDeleted: isDeleted ?? this.isDeleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

// كلاس لإدارة قائمة الملاحظات
class NotesManager {
  static final List<NoteModels> _notes = []; // قائمة الملاحظات

  // دالة للحصول على جميع الملاحظات
  static List<NoteModels> getAllNotes() {
    return _notes;
  }

  // دالة للحصول على الملاحظات غير المحذوفة
  static List<NoteModels> getActiveNotes() {
    return _notes.where((note) => !note.isDeleted).toList();
  }

  // دالة للحصول على الملاحظات المفضلة
  static List<NoteModels> getFavoriteNotes() {
    return _notes.where((note) => note.isFavorite && !note.isDeleted).toList();
  }

  // دالة للحصول على الملاحظات المحذوفة
  static List<NoteModels> getDeletedNotes() {
    return _notes.where((note) => note.isDeleted).toList();
  }

  // دالة لإضافة ملاحظة جديدة
  static void addNote(NoteModels note) {
    _notes.add(note);
  }

  // دالة لتحديث ملاحظة موجودة
  static void updateNote(NoteModels updatedNote) {
    final index = _notes.indexWhere((note) => note.id == updatedNote.id);
    if (index != -1) {
      _notes[index] = updatedNote;
    }
  }

  // دالة لحذف ملاحظة (نقلها إلى سلة المهملات)
  static void deleteNote(String noteId) {
    final index = _notes.indexWhere((note) => note.id == noteId);
    if (index != -1) {
      _notes[index] = _notes[index].copyWith(
        isDeleted: true,
        updatedAt: DateTime.now(),
      );
    }
  }

  // دالة لاستعادة ملاحظة من سلة المهملات
  static void restoreNote(String noteId) {
    final index = _notes.indexWhere((note) => note.id == noteId);
    if (index != -1) {
      _notes[index] = _notes[index].copyWith(
        isDeleted: false,
        updatedAt: DateTime.now(),
      );
    }
  }

  // دالة لحذف ملاحظة نهائياً
  static void permanentDeleteNote(String noteId) {
    _notes.removeWhere((note) => note.id == noteId);
  }

  // دالة لتغيير حالة المفضلة
  static void toggleFavorite(String noteId) {
    final index = _notes.indexWhere((note) => note.id == noteId);
    if (index != -1) {
      _notes[index] = _notes[index].copyWith(
        isFavorite: !_notes[index].isFavorite,
        updatedAt: DateTime.now(),
      );
    }
  }
}
