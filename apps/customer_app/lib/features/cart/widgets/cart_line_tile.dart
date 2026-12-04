import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/utils/money.dart';
import '../../catalog/widgets/product_image.dart';
import '../controllers/cart_session_controller.dart';
import '../models/cart.dart';

class CartLineTile extends StatelessWidget {
  const CartLineTile({
    super.key,
    required this.cart,
    required this.line,
    required this.currency,
  });

  final CustomerCart cart;
  final CartLine line;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = Get.find<CartSessionController>();
    final variant = line.variant;
    final busy = controller.isLineBusy(line.id);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => Get.toNamed(
              AppRoutes.productDetailOf(
                cart.store.slug,
                variant.productSlug,
              ),
              parameters: {
                'slug': cart.store.slug,
                'product': variant.productSlug,
                'currency': 'SYP',
                'store': cart.store.id,
                'name': cart.store.name,
              },
            ),
            borderRadius: BorderRadius.circular(12),
            child: ProductImage(
              url: variant.image,
              initial: variant.initial,
              size: 56,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  variant.productName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (variant.displayLabel != 'قياسي') ...[
                  const SizedBox(height: 2),
                  Text(
                    variant.displayLabel,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                Text(
                  formatMoney(line.lineTotal, currency: currency),
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: AppColors.midnight,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _QuantityStepper(
            quantity: line.quantity,
            busy: busy,
            onMinus: () => controller.decrementLine(cart, line),
            onPlus: () => controller.incrementLine(cart, line),
          ),
        ],
      ),
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  const _QuantityStepper({
    required this.quantity,
    required this.busy,
    required this.onMinus,
    required this.onPlus,
  });

  final int quantity;
  final bool busy;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: busy
          ? const Padding(
              padding: EdgeInsets.all(12),
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: onMinus,
                  icon: const Icon(Icons.remove, size: 18),
                ),
                Text(
                  '$quantity',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: onPlus,
                  icon: const Icon(Icons.add, size: 18),
                ),
              ],
            ),
    );
  }
}