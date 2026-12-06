import '../../../core/utils/json_read.dart';

/// تقييم على جدار المتجر `GET /stores/{slug}/reviews/`.
class PublicReview {
  const PublicReview({
    required this.id,
    required this.rating,
    required this.comment,
    required this.customerName,
    required this.productName,
    required this.storeReply,
    required this.repliedAt,
    required this.createdAt,
  });

  final String id;
  final int rating;
  final String comment;
  final String customerName;
  final String productName;
  final String storeReply;
  final String? repliedAt;
  final String createdAt;

  bool get hasStoreReply => storeReply.trim().isNotEmpty;

  factory PublicReview.fromJson(Map<String, dynamic> json) {
    return PublicReview(
      id: readString(json['id']),
      rating: readInt(json['rating']),
      comment: readString(json['comment']),
      customerName: readString(json['customer_name']),
      productName: readString(json['product_name']),
      storeReply: readString(json['store_reply']),
      repliedAt: readNullableString(json['replied_at']),
      createdAt: readString(json['created_at']),
    );
  }
}