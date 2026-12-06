import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/utils/money.dart';
import '../controllers/cart_session_controller.dart';
import '../models/cart.dart';
import 'cart_coupon_bar.dart';
import 'cart_line_tile.dart';

class CartStoreCard extends StatelessWidget {
  const CartStoreCard({
    super.key,
    required this.cart,
    required this.currency,
  });

  final CustomerCart cart;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: scheme.outlineVariant),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A0B1F33),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.cyanSoft,
                    child: Text(
                      cart.store.initial,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppColors.midnight,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cart.store.name,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${cart.itemCount} قطعة',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: Icon(Icons.more_vert, color: scheme.onSurfaceVariant),
                    onSelected: (value) => _onMenu(context, value),
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'clear',
                        child: Text('تفريغ السلة'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            CartCouponBar(cart: cart),
            for (var i = 0; i < cart.items.length; i++) ...[
              CartLineTile(
                cart: cart,
                line: cart.items[i],
                currency: currency,
              ),
              if (i < cart.items.length - 1)
                Divider(height: 1, indent: 16, endIndent: 16, color: scheme.outlineVariant),
            ],
            Divider(height: 1, color: scheme.outlineVariant),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              child: Column(
                children: [
                  _TotalRow(
                    label: 'المجموع الفرعي',
                    value: formatMoney(cart.subtotal, currency: currency),
                  ),
                  if (_hasDiscount(cart.discountTotal)) ...[
                    const SizedBox(height: 4),
                    _TotalRow(
                      label: cart.coupon != null
                          ? 'خصم (${cart.coupon!.code})'
                          : 'خصم',
                      value: '− ${formatMoney(cart.discountTotal, currency: currency)}',
                      valueColor: AppColors.cyanInk,
                    ),
                  ],
                  const SizedBox(height: 8),
                  _TotalRow(
                    label: 'إجمالي المتجر',
                    value: formatMoney(cart.total, currency: currency),
                    emphasized: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _hasDiscount(String raw) {
    final value = double.tryParse(raw.trim());
    return value != null && value > 0;
  }

  Future<void> _onMenu(BuildContext context, String value) async {
    if (value != 'clear') return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('تفريغ السلة'),
        content: Text('تفريغ سلة ${cart.store.name}؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('تفريغ'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final message = await Get.find<CartSessionController>().clearStoreCart(cart);
    if (message != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }
}

class _TotalRow extends StatelessWidget {
  const _TotalRow({
    required this.label,
    required this.value,
    this.emphasized = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool emphasized;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: emphasized ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
        Text(
          value,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: emphasized ? FontWeight.w800 : FontWeight.w600,
            color: valueColor ?? AppColors.midnight,
          ),
        ),
      ],
    );
  }
}