import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/utils/money.dart';
import '../models/product.dart';
import 'product_image.dart';

/// بطاقة منتج في قائمة المتجر: صورة، اسم، سعر، وحالة التوفّر.
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.currency,
    required this.onTap,
  });

  final ProductSummary product;
  final String currency;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final struck = product.struckPrice;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ProductImage(
                url: product.image,
                initial: product.initial,
                size: 76,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          formatMoney(product.price, currency: currency),
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: AppColors.midnight,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (struck != null) ...[
                          const SizedBox(width: 8),
                          Text(
                            formatMoney(struck, currency: currency),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.outline,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (!product.isOrderable) ...[
                      const SizedBox(height: 6),
                      _UnavailablePill(inStock: product.inStock),
                    ] else if (product.ratingCount > 0) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 16,
                            color: AppColors.cyanInk,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${product.avgRating.toStringAsFixed(1)} (${product.ratingCount})',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.chevron_left, color: scheme.outline),
            ],
          ),
        ),
      ),
    );
  }
}

class _UnavailablePill extends StatelessWidget {
  const _UnavailablePill({required this.inStock});

  /// نفدت الكمية ≠ موقوف من المتجر؛ الرسالة تفرّق بينهما.
  final bool inStock;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        inStock ? 'غير متاح حالياً' : 'نفدت الكمية',
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
