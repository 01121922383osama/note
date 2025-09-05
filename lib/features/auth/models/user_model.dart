/// نموذج بيانات المستخدم
/// يحتوي على جميع المعلومات الخاصة بالمستخدم
class User {
  final String id; // معرف المستخدم الفريد
  final String email; // البريد الإلكتروني
  final String fullName; // الاسم الكامل
  final DateTime createdAt; // تاريخ إنشاء الحساب
  final DateTime updatedAt; // تاريخ آخر تحديث

  User({
    required this.id,
    required this.email,
    required this.fullName,
    required this.createdAt,
    required this.updatedAt,
  });

  /// إنشاء مستخدم من بيانات Firebase
  factory User.fromFirebaseUser(String id, String email, String fullName) {
    final now = DateTime.now();
    return User(
      id: id,
      email: email,
      fullName: fullName,
      createdAt: now,
      updatedAt: now,
    );
  }

  /// إنشاء مستخدم من بيانات JSON
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      fullName: json['fullName'] ?? '',
      createdAt: DateTime.parse(
        json['createdAt'] ?? DateTime.now().toIso8601String(),
      ),
      updatedAt: DateTime.parse(
        json['updatedAt'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  /// تحويل المستخدم إلى بيانات JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'fullName': fullName,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  /// إنشاء نسخة جديدة من المستخدم مع تحديث بعض الحقول
  User copyWith({
    String? id,
    String? email,
    String? fullName,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
