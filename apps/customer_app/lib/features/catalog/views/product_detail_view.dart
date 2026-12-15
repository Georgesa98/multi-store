import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/utils/media_url.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../cart/controllers/cart_session_controller.dart';
import '../../shell/controllers/shell_controller.dart';
import '../../shell/widgets/shell_scaffold.dart';
import '../controllers/product_detail_controller.dart';
import '../models/product.dart';
import '../widgets/product_image.dart';

/// صفحة منتج: الوصف والمتغيّرات وأسعارها.
class ProductDetailView extends GetView<ProductDetailController> {
  const ProductDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final detail = controller.detail.value;
      final showBar = !controller.isLoading.value &&
          controller.error.value == null &&
          detail != null;

      return ShellScaffold(
        appBar: AppBar(
          title: Text(
            detail?.product.name ?? 'المنتج',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        pageBar: showBar
            ? _AddToCartBar(
                currency: currencyLabel(controller.currencyCode),
              )
            : null,
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          final error = controller.error.value;
          final loaded = controller.detail.value;
          if (error != null || loaded == null) {
            return AppErrorView(
              message: error ?? 'تعذّر تحميل المنتج.',
              onRetry: controller.load,
            );
          }

          return _Body(
            detail: loaded,
            currency: currencyLabel(controller.currencyCode),
          );
        }),
      );
    });
  }
}

class _ProductHero extends StatelessWidget {
  const _ProductHero({required this.detail});

  final ProductDetail detail;

  @override
  Widget build(BuildContext context) {
    final product = detail.product;
    final urls = <String>[];

    void add(String? raw) {
      if (!hasResolvableMediaUrl(raw)) return;
      final resolved = resolveMediaUrl(raw);
      if (!urls.contains(resolved)) urls.add(resolved);
    }

    add(product.image);
    for (final photo in detail.images) {
      add(photo.image);
    }

    if (urls.isEmpty) {
      return ProductImage(url: '', initial: product.initial, size: 220);
    }
    if (urls.length == 1) {
      return ProductImage(url: urls.first, initial: product.initial, size: 220);
    }

    return SizedBox(
      height: 220,
      width: 220,
      child: PageView.builder(
        itemCount: urls.length,
        itemBuilder: (context, index) => ProductImage(
          url: urls[index],
          initial: product.initial,
          size: 220,
        ),
      ),
    );
  }
}

class _Body extends GetView<ProductDetailController> {
  const _Body({required this.detail, required this.currency});

  final ProductDetail detail;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final product = detail.product;
    final struck = product.struckPrice;
    final showVariants = detail.variants.length > 1;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
      children: [
        Center(child: _ProductHero(detail: detail)),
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
                  Obx(
                    () => _VariantRow(
                      variant: detail.variants[i],
                      currency: currency,
                      selected:
                          controller.selectedVariantId.value ==
                          detail.variants[i].id,
                      onTap: detail.variants[i].isActive &&
                              detail.variants[i].inStock
                          ? () => controller.selectVariant(detail.variants[i].id)
                          : null,
                    ),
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
  const _VariantRow({
    required this.variant,
    required this.currency,
    required this.selected,
    this.onTap,
  });

  final ProductVariant variant;
  final String currency;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final available = variant.isActive && variant.inStock;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              size: 20,
              color: selected ? AppColors.cyanInk : scheme.outline,
            ),
            const SizedBox(width: 10),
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
      ),
    );
  }
}

class _AddToCartBar extends GetView<ProductDetailController> {
  const _AddToCartBar({required this.currency});

  final String currency;

  Future<void> _onAdd() => controller.addToCart();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final cartSession = Get.find<CartSessionController>();

    return Obx(() {
      final cartBusy = cartSession.adding.value;
      final canAdd = controller.canAddToCart && !cartBusy;
      final toast = controller.toast.value;

      return SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          decoration: BoxDecoration(
            color: scheme.surface,
            border: Border(top: BorderSide(color: scheme.outlineVariant)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: toast == null
                    ? const SizedBox.shrink()
                    : _CartToast(
                        key: ValueKey(toast),
                        message: toast,
                        success: controller.toastSuccess.value,
                      ),
              ),
              if (toast != null) const SizedBox(height: 10),
              Row(
                children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: scheme.outlineVariant),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: canAdd ? controller.decrementQuantity : null,
                      icon: const Icon(Icons.remove, size: 18),
                    ),
                    Obx(
                      () => SizedBox(
                        width: 28,
                        child: Text(
                          '${controller.quantity.value}',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: canAdd ? controller.incrementQuantity : null,
                      icon: const Icon(Icons.add, size: 18),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: canAdd ? _onAdd : null,
                  child: cartBusy
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('أضف إلى السلة'),
                ),
              ),
                ],
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _CartToast extends StatelessWidget {
  const _CartToast({
    super.key,
    required this.message,
    required this.success,
  });

  final String message;
  final bool success;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: success ? AppColors.midnight : theme.colorScheme.error,
      borderRadius: BorderRadius.circular(12),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        child: Row(
          children: [
            Icon(
              success ? Icons.check_circle_outline : Icons.error_outline,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (success)
              TextButton(
                onPressed: () {
                  Get.find<ProductDetailController>().dismissToast();
                  Get.find<ShellController>().select(1);
                },
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.cyan,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('السلة'),
              ),
          ],
        ),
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