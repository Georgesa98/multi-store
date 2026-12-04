import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/utils/order_status.dart';

class OrderStatusChip extends StatelessWidget {
  const OrderStatusChip({super.key, required this.status});

  final String status;

  Color _color() {
    switch (status) {
      case 'delivered':
        return AppColors.cyanInk;
      case 'cancelled':
      case 'refunded':
        return Colors.red.shade700;
      case 'out_for_delivery':
      case 'assigned':
        return AppColors.midnight;
      default:
        return AppColors.slate;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: _color().withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        orderStatusLabel(status),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: _color(),
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}