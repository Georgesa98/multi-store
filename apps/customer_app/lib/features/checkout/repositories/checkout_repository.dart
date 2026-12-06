import '../../../core/api/api_client.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/utils/json_read.dart';
import '../models/checkout.dart';

class CheckoutRepository {
  CheckoutRepository(this._api);

  final ApiClient _api;

  Future<CheckoutPreview> preview({
    required String addressId,
    required List<String> storeIds,
  }) async {
    final data = await _api.get(
      ApiConstants.checkoutPreviewPath,
      query: {
        'address_id': addressId,
        'store_ids': storeIds.join(','),
      },
    );
    return CheckoutPreview.fromJson(readMap(data));
  }

  Future<CheckoutGroup> checkout({
    required String addressId,
    required List<String> storeIds,
    required String idempotencyKey,
    String notes = '',
  }) async {
    final data = await _api.post(
      ApiConstants.checkoutPath,
      data: {
        'address_id': addressId,
        'store_ids': storeIds,
        'notes': notes,
      },
      headers: {'Idempotency-Key': idempotencyKey},
    );
    return CheckoutGroup.fromJson(readMap(data));
  }
}