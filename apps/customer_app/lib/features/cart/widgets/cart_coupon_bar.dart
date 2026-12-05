import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/cart_session_controller.dart';
import '../models/cart.dart';

class CartCouponBar extends StatefulWidget {
  const CartCouponBar({super.key, required this.cart});

  final CustomerCart cart;

  @override
  State<CartCouponBar> createState() => _CartCouponBarState();
}

class _CartCouponBarState extends State<CartCouponBar> {
  final _codeController = TextEditingController();
  final _session = Get.find<CartSessionController>();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    final message = await _session.applyCoupon(widget.cart, _codeController.text);
    if (!mounted) return;
    if (message != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    } else {
      _codeController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final busy = _session.isCouponBusy(widget.cart.id);
    final hasCoupon = widget.cart.coupon != null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hasCoupon)
            Row(
              children: [
                Icon(Icons.local_offer_outlined, size: 18, color: theme.colorScheme.secondary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'كوبون: ${widget.cart.coupon!.code}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: busy
                      ? null
                      : () async {
                          final message = await _session.removeCoupon(widget.cart);
                          if (message != null && context.mounted) {
                            ScaffoldMessenger.of(context)
                                .showSnackBar(SnackBar(content: Text(message)));
                          }
                        },
                  child: const Text('إزالة'),
                ),
              ],
            )
          else
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _codeController,
                    enabled: !busy,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      hintText: 'رمز الكوبون',
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.tonal(
                  onPressed: busy ? null : _apply,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(72, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                  child: busy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('تطبيق'),
                ),
              ],
            ),
        ],
      ),
    );
  }
}