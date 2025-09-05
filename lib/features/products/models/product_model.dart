/// نموذج بيانات المنتج
/// يحتوي على جميع المعلومات الخاصة بالمنتج
class Product {
  final int id; // معرف المنتج الفريد
  final String title; // عنوان المنتج
  final String description; // وصف المنتج
  final double price; // السعر الأصلي
  final double discountPercentage; // نسبة الخصم
  final double rating; // تقييم المنتج
  final int stock; // كمية المخزون
  final String brand; // ماركة المنتج
  final String category; // فئة المنتج
  final String thumbnail; // الصورة المصغرة
  final List<String> images; // قائمة الصور

  Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.discountPercentage,
    required this.rating,
    required this.stock,
    required this.brand,
    required this.category,
    required this.thumbnail,
    required this.images,
  });

  /// إنشاء منتج من بيانات JSON
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      discountPercentage: (json['discountPercentage'] ?? 0).toDouble(),
      rating: (json['rating'] ?? 0).toDouble(),
      stock: json['stock'] ?? 0,
      brand: json['brand'] ?? '',
      category: json['category'] ?? '',
      thumbnail: json['thumbnail'] ?? '',
      images: List<String>.from(json['images'] ?? []),
    );
  }

  /// تحويل المنتج إلى بيانات JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'price': price,
      'discountPercentage': discountPercentage,
      'rating': rating,
      'stock': stock,
      'brand': brand,
      'category': category,
      'thumbnail': thumbnail,
      'images': images,
    };
  }

  /// حساب السعر بعد الخصم
  double get discountedPrice {
    return price - (price * discountPercentage / 100);
  }

  /// إنشاء نسخة جديدة من المنتج مع تحديث بعض الحقول
  Product copyWith({
    int? id,
    String? title,
    String? description,
    double? price,
    double? discountPercentage,
    double? rating,
    int? stock,
    String? brand,
    String? category,
    String? thumbnail,
    List<String>? images,
  }) {
    return Product(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      price: price ?? this.price,
      discountPercentage: discountPercentage ?? this.discountPercentage,
      rating: rating ?? this.rating,
      stock: stock ?? this.stock,
      brand: brand ?? this.brand,
      category: category ?? this.category,
      thumbnail: thumbnail ?? this.thumbnail,
      images: images ?? this.images,
    );
  }
}
