import '../../../core/api/api_client.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/utils/json_read.dart';
import '../models/review.dart';

class ReviewRepository {
  ReviewRepository(this._api);

  final ApiClient _api;

  Future<ItemReview> create({
    required String orderItemId,
    required int rating,
    String comment = '',
  }) async {
    final data = await _api.post(
      ApiConstants.orderItemReviewPath(orderItemId),
      data: {
        'rating': rating,
        'comment': comment,
      },
    );
    return ItemReview.fromJson(readMap(data));
  }
}