import '../../../core/api/api_client.dart';
import '../../../core/api/pagination.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/utils/json_read.dart';
import '../models/product.dart';
import '../models/product_category.dart';

/// قراءة كتالوج متجر واحد. مثل بقية المتجر، هذه النداءات عامة بلا تسجيل دخول.
class CatalogRepository {
  CatalogRepository(this._api);

  final ApiClient _api;

  /// الأقسام تصل مصفوفة كاملة بلا ترقيم، فالترتيب على الخادم هو المعتمد.
  Future<List<ProductCategory>> categories(String storeSlug) async {
    final data = await _api.get(
      ApiConstants.storeCategoriesPath(storeSlug),
      authenticated: false,
    );
    if (data is! List) return const [];
    return data
        .whereType<Map>()
        .map((item) => ProductCategory.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<PageResult<ProductSummary>> products(
    String storeSlug, {
    int page = 1,
    int pageSize = 12,
    String? category,
    String? query,
    bool? inStock,
  }) {
    return _api.getPage<ProductSummary>(
      ApiConstants.storeProductsPath(storeSlug),
      query: {
        'page': page,
        'page_size': pageSize,
        // الخادم يرشّح القسم بالـ slug لا بالمعرّف.
        'category': ?category,
        'q': ?query,
        'in_stock': ?inStock,
      },
      parse: ProductSummary.fromJson,
      authenticated: false,
    );
  }

  Future<ProductDetail> product(String storeSlug, String productSlug) async {
    final data = await _api.get(
      ApiConstants.storeProductPath(storeSlug, productSlug),
      authenticated: false,
    );
    return ProductDetail.fromJson(readMap(data));
  }
}
