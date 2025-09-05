import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;

import '../models/user_model.dart';

/// مستودع المصادقة
/// يتعامل مع جميع عمليات المصادقة باستخدام Firebase
class AuthRepository {
  // مثيل Firebase Auth
  final firebase_auth.FirebaseAuth _firebaseAuth =
      firebase_auth.FirebaseAuth.instance;

  /// تيار تغييرات حالة المصادقة
  Stream<firebase_auth.User?> get authStateChanges =>
      _firebaseAuth.authStateChanges();

  /// المستخدم الحالي
  firebase_auth.User? get currentUser => _firebaseAuth.currentUser;

  /// تسجيل الدخول بالبريد الإلكتروني وكلمة المرور
  Future<User?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      // محاولة تسجيل الدخول
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null) {
        final firebaseUser = credential.user!;
        // تحويل مستخدم Firebase إلى نموذج المستخدم
        return User.fromFirebaseUser(
          firebaseUser.uid,
          firebaseUser.email ?? '',
          firebaseUser.displayName ?? '',
        );
      }
      return null;
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  /// إنشاء حساب جديد بالبريد الإلكتروني وكلمة المرور
  Future<User?> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      // إنشاء حساب جديد
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null) {
        final firebaseUser = credential.user!;
        // تحديث اسم المستخدم
        await firebaseUser.updateDisplayName(fullName);
        await firebaseUser.reload();

        // تحويل مستخدم Firebase إلى نموذج المستخدم
        return User.fromFirebaseUser(
          firebaseUser.uid,
          firebaseUser.email ?? '',
          fullName,
        );
      }
      return null;
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  /// تسجيل الخروج
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }

  /// معالجة أخطاء المصادقة
  String _handleAuthException(firebase_auth.FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found for that email.';
      case 'wrong-password':
        return 'Wrong password provided.';
      case 'email-already-in-use':
        return 'The account already exists for that email.';
      case 'weak-password':
        return 'The password provided is too weak.';
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'operation-not-allowed':
        return 'Email/password accounts are not enabled.';
      default:
        return 'An error occurred: ${e.message}';
    }
  }
}
