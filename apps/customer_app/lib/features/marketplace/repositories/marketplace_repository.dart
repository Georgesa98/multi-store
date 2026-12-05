import '../../../core/api/api_client.dart';
import '../../../core/api/pagination.dart';
import '../../../core/constants/api_constants.dart';
import '../models/marketplace_category.dart';
import '../models/marketplace_product.dart';

/// اكتشاف السوق: منتجات وأقسام على مستوى المنصّة، بلا تسجيل دخول.
class MarketplaceRepository {
  MarketplaceRepository(this._api);

  final ApiClient _api;

  Future<List<MarketplaceCategory>> categories({String? ordering}) async {
    final data = await _api.get(
      ApiConstants.marketplaceCategoriesPath,
      query: {'ordering': ?ordering},
      authenticated: false,
    );
    if (data is! List) return const [];
    return data
        .whereType<Map>()
        .map(
          (item) => MarketplaceCategory.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }

  Future<PageResult<MarketplaceProduct>> products({
    int page = 1,
    int pageSize = 12,
    String? query,
    String? categoryName,
    String? storeSlug,
    bool? inStock,
    String? minPrice,
    String? maxPrice,
    String? ordering,
  }) {
    return _api.getPage<MarketplaceProduct>(
      ApiConstants.marketplaceProductsPath,
      query: {
        'page': page,
        'page_size': pageSize,
        if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
        if (categoryName != null && categoryName.trim().isNotEmpty)
          'category': categoryName.trim(),
        'store': ?storeSlug,
        'in_stock': ?inStock,
        'min_price': ?minPrice,
        'max_price': ?maxPrice,
        'ordering': ?ordering,
      },
      parse: MarketplaceProduct.fromJson,
      authenticated: false,
    );
  }
}