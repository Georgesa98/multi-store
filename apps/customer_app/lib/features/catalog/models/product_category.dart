import '../../../core/utils/json_read.dart';

/// قسم داخل متجر واحد، من `GET /stores/{slug}/categories/`.
///
/// هذا النداء يعيد مصفوفة عادية بلا ترقيم، لا `{count, results}`.
class ProductCategory {
  const ProductCategory({
    required this.id,
    required this.name,
    required this.slug,
    required this.parent,
    required this.sortOrder,
    required this.isActive,
  });

  final String id;
  final String name;
  final String slug;
  final String? parent;
  final int sortOrder;
  final bool isActive;

  factory ProductCategory.fromJson(Map<String, dynamic> json) {
    return ProductCategory(
      id: readString(json['id']),
      name: readString(json['name']),
      slug: readString(json['slug']),
      parent: readNullableString(json['parent']),
      sortOrder: readInt(json['sort_order']),
      isActive: readBool(json['is_active'], fallback: true),
    );
  }
}
