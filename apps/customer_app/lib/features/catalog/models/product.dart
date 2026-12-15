import '../../../core/utils/json_read.dart';

/// منتج كما يظهر في قائمة المتجر `GET /stores/{slug}/products/`.
///
/// السعر يصل **نصاً** (`"12000.00"`) لا رقماً؛ نبقيه نصاً حتى لا يمسّه
/// تقريب `double` في أي يوم.
class ProductSummary {
  const ProductSummary({
    required this.id,
    required this.name,
    required this.slug,
    required this.categorySlug,
    required this.image,
    required this.price,
    required this.compareAtPrice,
    required this.inStock,
    required this.isAvailable,
    required this.avgRating,
    required this.ratingCount,
    required this.soldCount,
  });

  final String id;
  final String name;
  final String slug;
  final String categorySlug;
  final String image;
  final String price;
  final String? compareAtPrice;
  final bool inStock;
  final bool isAvailable;
  final double avgRating;
  final int ratingCount;
  final int soldCount;

  bool get hasImage =>
      image.trim().isNotEmpty &&
      (image.startsWith('http://') ||
          image.startsWith('https://') ||
          image.startsWith('media/') ||
          image.startsWith('/media/'));

  /// متاح للطلب فعلاً: الكمية موجودة والمنتج غير مخفي.
  bool get isOrderable => inStock && isAvailable;

  /// سعر قبل الخصم، ويُعرض مشطوباً فقط إذا كان أعلى من الحالي.
  String? get struckPrice {
    final compare = compareAtPrice;
    if (compare == null || compare.isEmpty) return null;
    final before = double.tryParse(compare);
    final now = double.tryParse(price);
    if (before == null || now == null || before <= now) return null;
    return compare;
  }

  String get initial => name.trim().isEmpty ? '؟' : name.trim().substring(0, 1);

  factory ProductSummary.fromJson(Map<String, dynamic> json) {
    return ProductSummary(
      id: readString(json['id']),
      name: readString(json['name']),
      slug: readString(json['slug']),
      categorySlug: readString(json['category_slug']),
      image: readNullableString(json['image']) ?? '',
      price: readString(json['price']),
      compareAtPrice: readNullableString(json['compare_at_price']),
      inStock: readBool(json['in_stock']),
      isAvailable: readBool(json['is_available'], fallback: true),
      avgRating: readNullableDouble(json['avg_rating']) ?? 0,
      ratingCount: readInt(json['rating_count']),
      soldCount: readInt(json['sold_count']),
    );
  }
}

/// حجم/خيار بيع للمنتج، مثل «وسط» أو «عائلي».
///
/// كل منتج يملك متغيّراً واحداً على الأقل (`Default`)، والكمية والمخزون
/// موجودان هنا فقط — لا على المنتج نفسه.
class ProductVariant {
  const ProductVariant({
    required this.id,
    required this.sku,
    required this.label,
    required this.price,
    required this.compareAtPrice,
    required this.stockQty,
    required this.isActive,
  });

  final String id;
  final String sku;
  final String label;
  final String price;
  final String? compareAtPrice;
  final int stockQty;
  final bool isActive;

  bool get inStock => stockQty > 0;

  /// اسم «Default» تقني من الخادم؛ نقول «قياسي» بدل تسريب الإنجليزية.
  String get displayLabel =>
      label.trim().isEmpty || label.trim().toLowerCase() == 'default'
      ? 'قياسي'
      : label.trim();

  factory ProductVariant.fromJson(Map<String, dynamic> json) {
    return ProductVariant(
      id: readString(json['id']),
      sku: readString(json['sku']),
      label: readString(json['label']),
      price: readString(json['price']),
      compareAtPrice: readNullableString(json['compare_at_price']),
      stockQty: readInt(json['stock_qty']),
      isActive: readBool(json['is_active'], fallback: true),
    );
  }
}

/// صورة إضافية للمنتج.
///
/// اسمها في العقد `ProductImage`، لكن هذا الاسم مستخدم لودجت الصورة نفسه،
/// واسم واحد لدلالتين يربك كل قارئ لاحق.
class ProductPhoto {
  const ProductPhoto({required this.id, required this.image, required this.alt});

  final String id;
  final String image;
  final String alt;

  bool get hasUrl =>
      image.trim().isNotEmpty &&
      (image.startsWith('http://') ||
          image.startsWith('https://') ||
          image.startsWith('media/') ||
          image.startsWith('/media/'));

  factory ProductPhoto.fromJson(Map<String, dynamic> json) {
    final url = readNullableString(json['url']) ?? readNullableString(json['image']) ?? '';
    return ProductPhoto(
      id: readString(json['id']),
      image: url,
      alt: readString(json['alt']),
    );
  }
}

/// صفحة المنتج: نفس بيانات القائمة + الوصف والمتغيّرات والصور.
class ProductDetail {
  const ProductDetail({
    required this.product,
    required this.description,
    required this.variants,
    required this.images,
  });

  final ProductSummary product;
  final String description;
  final List<ProductVariant> variants;
  final List<ProductPhoto> images;

  factory ProductDetail.fromJson(Map<String, dynamic> json) {
    return ProductDetail(
      product: ProductSummary.fromJson(json),
      description: readString(json['description']),
      variants: readMapList(json['variants'])
          .map(ProductVariant.fromJson)
          .toList(),
      images: readMapList(json['images']).map(ProductPhoto.fromJson).toList(),
    );
  }
}
