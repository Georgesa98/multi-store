import 'package:customer_app/features/reviews/models/public_review.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('PublicReview يعرض رد المتجر عند وجوده', () {
    final review = PublicReview.fromJson({
      'id': 'r1',
      'rating': 5,
      'comment': 'ممتاز',
      'customer_name': 'أحمد',
      'product_name': 'بيتزا',
      'store_reply': 'شكراً لك',
      'replied_at': '2025-01-01T00:00:00Z',
      'created_at': '2025-01-01T00:00:00Z',
      'order_item': 'oi1',
    });

    expect(review.hasStoreReply, isTrue);
    expect(review.rating, 5);
  });
}