import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_error_view.dart';
import '../controllers/product_detail_controller.dart';
import '../models/product.dart';
import '../widgets/product_image.dart';

/// صفحة منتج: الوصف والمتغيّرات وأسعارها.
class ProductDetailView extends GetView<ProductDetailController> {
  const ProductDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Obx(
          () => Text(
            controller.detail.value?.product.name ?? 'المنتج',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final error = controller.error.value;
        final detail = controller.detail.value;
        if (error != null || detail == null) {
          return AppErrorView(
            message: error ?? 'تعذّر تحميل المنتج.',
            onRetry: controller.load,
          );
        }

        return _Body(detail: detail, currency: currencyLabel(controller.currencyCode));
      }),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.detail, required this.currency});

  final ProductDetail detail;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final product = detail.product;
    final struck = product.struckPrice;
    // متغيّر واحد اسمه «Default» لا يقول شيئاً للمستخدم، فلا نعرض قائمة بحجم ١.
    final showVariants = detail.variants.length > 1;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Center(
          child: ProductImage(
            url: product.image,
            initial: product.initial,
            size: 220,
          ),
        ),
        const SizedBox(height: 18),
        Text(
          product.name,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Text(
              formatMoney(product.price, currency: currency),
              style: theme.textTheme.titleLarge?.copyWith(
                color: AppColors.midnight,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (struck != null) ...[
              const SizedBox(width: 10),
              Text(
                formatMoney(struck, currency: currency),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.outline,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
            ],
          ],
        ),
        if (product.ratingCount > 0) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.star_rounded, size: 18, color: AppColors.cyanInk),
              const SizedBox(width: 4),
              Text(
                '${product.avgRating.toStringAsFixed(1)} · ${product.ratingCount} تقييم',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
        if (!product.isOrderable) ...[
          const SizedBox(height: 16),
          _Notice(
            icon: Icons.info_outline,
            text: product.inStock
                ? 'هذا المنتج غير متاح للطلب من المتجر حالياً.'
                : 'نفدت الكمية من هذا المنتج.',
          ),
        ],
        if (detail.description.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text(
            detail.description,
            style: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
          ),
        ],
        if (showVariants) ...[
          const SizedBox(height: 24),
          Text(
            'الخيارات',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < detail.variants.length; i++) ...[
                  if (i > 0) Divider(height: 1, color: scheme.outlineVariant),
                  _VariantRow(
                    variant: detail.variants[i],
                    currency: currency,
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _VariantRow extends StatelessWidget {
  const _VariantRow({required this.variant, required this.currency});

  final ProductVariant variant;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final available = variant.isActive && variant.inStock;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  variant.displayLabel,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  available
                      ? (variant.stockQty <= 5
                            ? 'آخر ${variant.stockQty} قطع'
                            : 'متوفر')
                      : 'غير متوفر',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: available ? AppColors.cyanInk : scheme.outline,
                  ),
                ),
              ],
            ),
          ),
          Text(
            formatMoney(variant.price, currency: currency),
            style: theme.textTheme.titleSmall?.copyWith(
              color: available ? AppColors.midnight : scheme.outline,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: scheme.onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
