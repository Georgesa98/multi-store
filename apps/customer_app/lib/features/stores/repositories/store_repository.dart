import '../../../core/api/api_client.dart';
import '../../../core/api/pagination.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/utils/json_read.dart';
import '../models/store_public.dart';

/// قراءة الكتالوج العام. كل هذه النداءات تعمل بلا تسجيل دخول.
class StoreRepository {
  StoreRepository(this._api);

  final ApiClient _api;

  Future<PageResult<StorePublic>> browse({
    int page = 1,
    int pageSize = 10,
    String? query,
    bool? isOpen,
    double? lat,
    double? lng,
    double? radiusKm,
    String? ordering,
  }) {
    return _api.getPage<StorePublic>(
      ApiConstants.storesPath,
      query: {
        'page': page,
        'page_size': pageSize,
        if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
        'is_open': ?isOpen,
        'lat': ?lat,
        'lng': ?lng,
        'radius': ?radiusKm,
        'ordering': ?ordering,
      },
      parse: StorePublic.fromJson,
      authenticated: false,
    );
  }

  Future<StoreDetail> detail(String slug) async {
    final data = await _api.get(
      ApiConstants.storePath(slug),
      authenticated: false,
    );
    return StoreDetail.fromJson(readMap(data));
  }
}
