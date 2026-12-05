import '../../../core/utils/json_read.dart';

/// قسم على مستوى السوق من `GET /categories/` — الاسم موحّد عبر المتاجر.
class MarketplaceCategory {
  const MarketplaceCategory({
    required this.name,
    required this.productCount,
    required this.storeCount,
  });

  final String name;
  final int productCount;
  final int storeCount;

  factory MarketplaceCategory.fromJson(Map<String, dynamic> json) {
    return MarketplaceCategory(
      name: readString(json['name']),
      productCount: readInt(json['product_count']),
      storeCount: readInt(json['store_count']),
    );
  }
}