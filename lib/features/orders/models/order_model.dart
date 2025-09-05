import '../../cart/models/cart_item_model.dart';

/// نموذج بيانات الطلب
/// يحتوي على جميع المعلومات الخاصة بالطلب
class Order {
  final String id; // معرف الطلب الفريد
  final String userId; // معرف المستخدم
  final List<OrderItem> items; // قائمة عناصر الطلب
  final double totalAmount; // المبلغ الإجمالي
  final DateTime orderDate; // تاريخ الطلب
  final String status; // حالة الطلب

  Order({
    required this.id,
    required this.userId,
    required this.items,
    required this.totalAmount,
    required this.orderDate,
    required this.status,
  });

  /// إنشاء طلب من عناصر السلة
  factory Order.fromCartItems(String userId, List<CartItem> cartItems) {
    // تحويل عناصر السلة إلى عناصر طلب
    final orderItems = cartItems
        .map(
          (cartItem) => OrderItem(
            productId: cartItem.productId,
            productTitle: cartItem.productTitle,
            productThumbnail: cartItem.productThumbnail,
            productPrice: cartItem.productPrice,
            quantity: cartItem.quantity,
          ),
        )
        .toList();

    // حساب المبلغ الإجمالي
    final totalAmount = cartItems.fold<double>(
      0.0,
      (sum, item) => sum + item.totalPrice,
    );

    return Order(
      id: 'order_${DateTime.now().millisecondsSinceEpoch}',
      userId: userId,
      items: orderItems,
      totalAmount: totalAmount,
      orderDate: DateTime.now(),
      status: 'completed',
    );
  }

  /// إنشاء طلب من بيانات JSON
  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      items:
          (json['items'] as List<dynamic>?)
              ?.map((item) => OrderItem.fromJson(item))
              .toList() ??
          [],
      totalAmount: (json['totalAmount'] ?? 0).toDouble(),
      orderDate: DateTime.parse(
        json['orderDate'] ?? DateTime.now().toIso8601String(),
      ),
      status: json['status'] ?? 'completed',
    );
  }

  /// تحويل الطلب إلى بيانات JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'items': items.map((item) => item.toJson()).toList(),
      'totalAmount': totalAmount,
      'orderDate': orderDate.toIso8601String(),
      'status': status,
    };
  }

  /// إنشاء نسخة جديدة من الطلب مع تحديث بعض الحقول
  Order copyWith({
    String? id,
    String? userId,
    List<OrderItem>? items,
    double? totalAmount,
    DateTime? orderDate,
    String? status,
  }) {
    return Order(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      items: items ?? this.items,
      totalAmount: totalAmount ?? this.totalAmount,
      orderDate: orderDate ?? this.orderDate,
      status: status ?? this.status,
    );
  }
}

/// نموذج بيانات عنصر الطلب
/// يحتوي على معلومات المنتج في الطلب
class OrderItem {
  final int productId; // معرف المنتج
  final String productTitle; // عنوان المنتج
  final String productThumbnail; // الصورة المصغرة للمنتج
  final double productPrice; // سعر المنتج
  final int quantity; // الكمية المطلوبة

  OrderItem({
    required this.productId,
    required this.productTitle,
    required this.productThumbnail,
    required this.productPrice,
    required this.quantity,
  });

  /// إنشاء عنصر طلب من بيانات JSON
  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      productId: json['productId'] ?? 0,
      productTitle: json['productTitle'] ?? '',
      productThumbnail: json['productThumbnail'] ?? '',
      productPrice: (json['productPrice'] ?? 0).toDouble(),
      quantity: json['quantity'] ?? 1,
    );
  }

  /// تحويل عنصر الطلب إلى بيانات JSON
  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'productTitle': productTitle,
      'productThumbnail': productThumbnail,
      'productPrice': productPrice,
      'quantity': quantity,
    };
  }

  /// حساب السعر الإجمالي للكمية
  double get totalPrice => productPrice * quantity;

  /// إنشاء نسخة جديدة من عنصر الطلب مع تحديث بعض الحقول
  OrderItem copyWith({
    int? productId,
    String? productTitle,
    String? productThumbnail,
    double? productPrice,
    int? quantity,
  }) {
    return OrderItem(
      productId: productId ?? this.productId,
      productTitle: productTitle ?? this.productTitle,
      productThumbnail: productThumbnail ?? this.productThumbnail,
      productPrice: productPrice ?? this.productPrice,
      quantity: quantity ?? this.quantity,
    );
  }
}
