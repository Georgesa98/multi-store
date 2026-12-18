import '../../../core/utils/json_read.dart';
import '../../catalog/models/product.dart';

/// منتج في نتائج `GET /products/` مع بيانات المتجر المضيف.
class MarketplaceProduct {
  const MarketplaceProduct({
    required this.summary,
    required this.store,
  });

  final ProductSummary summary;
  final PublicStoreBrief store;

  factory MarketplaceProduct.fromJson(Map<String, dynamic> json) {
    return MarketplaceProduct(
      summary: ProductSummary.fromJson(json),
      store: PublicStoreBrief.fromJson(readMap(json['store'])),
    );
  }
}

/// ملخّص متجر مضمّن داخل منتج السوق (`PublicStoreBrief` في العقد).
class PublicStoreBrief {
  const PublicStoreBrief({
    required this.id,
    required this.slug,
    required this.name,
    required this.logo,
  });

  final String id;
  final String slug;
  final String name;
  final String logo;

  String get initial => name.trim().isEmpty ? '؟' : name.trim().substring(0, 1);

  bool get hasLogo =>
      logo.trim().isNotEmpty &&
      (logo.startsWith('http://') ||
          logo.startsWith('https://') ||
          logo.startsWith('media/') ||
          logo.startsWith('/media/'));

  factory PublicStoreBrief.fromJson(Map<String, dynamic> json) {
    return PublicStoreBrief(
      id: readString(json['id']),
      slug: readString(json['slug']),
      name: readString(json['name']),
      logo: readNullableString(json['logo']) ?? '',
    );
  }
}