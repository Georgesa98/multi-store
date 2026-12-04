import '../../../core/api/api_client.dart';
import '../../../core/api/pagination.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/utils/json_read.dart';
import '../models/address.dart';

class AddressRepository {
  AddressRepository(this._api);

  final ApiClient _api;

  Future<PageResult<CustomerAddress>> list({int page = 1, int pageSize = 50}) {
    return _api.getPage<CustomerAddress>(
      ApiConstants.addressesPath,
      query: {'page': page, 'page_size': pageSize},
      parse: CustomerAddress.fromJson,
    );
  }

  Future<CustomerAddress> create(Map<String, dynamic> body) async {
    final data = await _api.post(ApiConstants.addressesPath, data: body);
    return CustomerAddress.fromJson(readMap(data));
  }

  Future<CustomerAddress> update(String id, Map<String, dynamic> body) async {
    final data = await _api.patch(ApiConstants.addressPath(id), data: body);
    return CustomerAddress.fromJson(readMap(data));
  }

  Future<void> delete(String id) => _api.delete(ApiConstants.addressPath(id));

  Future<CustomerAddress> setDefault(String id) async {
    final data = await _api.post(ApiConstants.addressSetDefaultPath(id));
    return CustomerAddress.fromJson(readMap(data));
  }
}