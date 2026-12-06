import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../reviews/models/public_review.dart';

class PublicReviewTile extends StatelessWidget {
  const PublicReviewTile({super.key, required this.review});

  final PublicReview review;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    review.customerName,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      size: 18,
                      color: AppColors.cyanInk,
                    ),
                    const SizedBox(width: 2),
                    Text('${review.rating}'),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              review.productName,
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            if (review.comment.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(review.comment),
            ],
            if (review.hasStoreReply) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'رد المتجر',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.cyanInk,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(review.storeReply),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}