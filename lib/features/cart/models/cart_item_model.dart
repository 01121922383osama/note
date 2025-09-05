import '../../products/models/product_model.dart';

/// نموذج بيانات عنصر السلة
/// يحتوي على معلومات المنتج المضاف للسلة مع الكمية
class CartItem {
  final String id; // معرف عنصر السلة الفريد
  final int productId; // معرف المنتج
  final String productTitle; // عنوان المنتج
  final String productThumbnail; // الصورة المصغرة للمنتج
  final double productPrice; // سعر المنتج
  final int quantity; // الكمية المطلوبة
  final DateTime addedAt; // تاريخ إضافة المنتج للسلة

  CartItem({
    required this.id,
    required this.productId,
    required this.productTitle,
    required this.productThumbnail,
    required this.productPrice,
    required this.quantity,
    required this.addedAt,
  });

  /// إنشاء عنصر سلة من منتج
  factory CartItem.fromProduct(Product product, {int quantity = 1}) {
    return CartItem(
      id: '${product.id}_${DateTime.now().millisecondsSinceEpoch}',
      productId: product.id,
      productTitle: product.title,
      productThumbnail: product.thumbnail,
      productPrice: product.price,
      quantity: quantity,
      addedAt: DateTime.now(),
    );
  }

  /// إنشاء عنصر سلة من بيانات JSON
  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      id: json['id'] ?? '',
      productId: json['productId'] ?? 0,
      productTitle: json['productTitle'] ?? '',
      productThumbnail: json['productThumbnail'] ?? '',
      productPrice: (json['productPrice'] ?? 0).toDouble(),
      quantity: json['quantity'] ?? 1,
      addedAt: DateTime.parse(
        json['addedAt'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  /// تحويل عنصر السلة إلى بيانات JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productId': productId,
      'productTitle': productTitle,
      'productThumbnail': productThumbnail,
      'productPrice': productPrice,
      'quantity': quantity,
      'addedAt': addedAt.toIso8601String(),
    };
  }

  /// حساب السعر الإجمالي للكمية
  double get totalPrice => productPrice * quantity;

  /// إنشاء نسخة جديدة من عنصر السلة مع تحديث بعض الحقول
  CartItem copyWith({
    String? id,
    int? productId,
    String? productTitle,
    String? productThumbnail,
    double? productPrice,
    int? quantity,
    DateTime? addedAt,
  }) {
    return CartItem(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      productTitle: productTitle ?? this.productTitle,
      productThumbnail: productThumbnail ?? this.productThumbnail,
      productPrice: productPrice ?? this.productPrice,
      quantity: quantity ?? this.quantity,
      addedAt: addedAt ?? this.addedAt,
    );
  }
}
