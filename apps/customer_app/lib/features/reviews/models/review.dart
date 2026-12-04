import '../../../core/utils/json_read.dart';

class ItemReview {
  const ItemReview({
    required this.id,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  final String id;
  final int rating;
  final String comment;
  final String createdAt;

  factory ItemReview.fromJson(Map<String, dynamic> json) {
    return ItemReview(
      id: readString(json['id']),
      rating: readInt(json['rating']),
      comment: readString(json['comment']),
      createdAt: readString(json['created_at']),
    );
  }
}