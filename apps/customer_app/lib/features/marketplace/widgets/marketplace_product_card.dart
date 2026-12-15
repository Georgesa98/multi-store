import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/utils/media_url.dart';
import '../../../core/utils/money.dart';
import '../../catalog/models/product.dart';
import '../models/marketplace_product.dart';

/// بطاقة منتج في شبكة السوق (عمودان): صورة، متجر، اسم، سعر.
class MarketplaceProductCard extends StatelessWidget {
  const MarketplaceProductCard({
    super.key,
    required this.item,
    required this.onTap,
    this.currency = 'ل.س',
  });

  final MarketplaceProduct item;
  final VoidCallback onTap;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final product = item.summary;
    final store = item.store;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final struck = product.struckPrice;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: _GridProductImage(product: product),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (store.hasLogo)
                          CircleAvatar(
                            radius: 8,
                            backgroundImage:
                                NetworkImage(resolveMediaUrl(store.logo)),
                          )
                        else
                          CircleAvatar(
                            radius: 8,
                            backgroundColor: scheme.surfaceContainerHighest,
                            child: Text(
                              store.initial,
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            store.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: AppColors.cyanInk,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Expanded(
                      child: Text(
                        product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          height: 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatMoney(product.price, currency: currency),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: AppColors.midnight,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (struck != null)
                      Text(
                        formatMoney(struck, currency: currency),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.outline,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    const SizedBox(height: 2),
                    _MetaRow(product: product),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GridProductImage extends StatelessWidget {
  const _GridProductImage({required this.product});

  final ProductSummary product;

  @override
  Widget build(BuildContext context) {
    final fallback = ColoredBox(
      color: AppColors.cyanSoft,
      child: Center(
        child: Text(
          product.initial,
          style: const TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.w700,
            color: AppColors.midnight,
          ),
        ),
      ),
    );

    if (!product.hasImage) return fallback;

    return Image.network(
      resolveMediaUrl(product.image),
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (_, _, _) => fallback,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const ColoredBox(
          color: AppColors.cyanSoft,
          child: Center(
            child: SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        );
      },
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.product});

  final ProductSummary product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (!product.isOrderable) {
      return Text(
        product.inStock ? 'غير متاح' : 'نفد',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.labelSmall?.copyWith(
          color: scheme.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
      );
    }

    final parts = <String>[];
    if (product.ratingCount > 0) {
      parts.add('★ ${product.avgRating.toStringAsFixed(1)}');
    }
    if (product.soldCount > 0) {
      parts.add('${product.soldCount} مبيعة');
    }
    if (parts.isEmpty) return const SizedBox.shrink();

    return Text(
      parts.join(' · '),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.labelSmall?.copyWith(
        color: scheme.onSurfaceVariant,
      ),
    );
  }
}