import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/utils/money.dart';
import '../../../core/utils/order_status.dart';
import '../../../core/widgets/app_error_view.dart';
import '../controllers/order_detail_controller.dart';
import '../models/order.dart';
import '../widgets/order_item_review_button.dart';
import '../widgets/order_status_chip.dart';
import '../widgets/order_tracking_panel.dart';

class OrderDetailView extends GetView<OrderDetailController> {
  const OrderDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تفاصيل الطلب')),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final error = controller.error.value;
        final order = controller.order.value;
        if (error != null || order == null) {
          return AppErrorView(
            message: error ?? 'تعذّر تحميل الطلب.',
            onRetry: controller.load,
          );
        }

        return _Body(order: order, controller: controller);
      }),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.order, required this.controller});

  final OrderDetail order;
  final OrderDetailController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currency = currencyLabel(order.summary.currency);
    final events = order.events;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        order.summary.store.name,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    OrderStatusChip(status: order.status),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'طلب ${order.summary.number}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                _InfoRow(
                  label: 'الدفع',
                  value: paymentStatusLabel(order.summary.paymentStatus),
                ),
                if (order.addressText.isNotEmpty)
                  _InfoRow(label: 'العنوان', value: order.addressText),
                if (order.customerNote.isNotEmpty)
                  _InfoRow(label: 'ملاحظة', value: order.customerNote),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        const OrderTrackingPanel(),
        const SizedBox(height: 14),
        Text(
          'المنتجات',
          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Card(
          margin: EdgeInsets.zero,
          child: Column(
            children: [
              for (var i = 0; i < order.items.length; i++) ...[
                ListTile(
                  title: Text(order.items[i].name),
                  subtitle: Text(
                    '${order.items[i].variantLabel} × ${order.items[i].quantity}',
                  ),
                  trailing: SizedBox(
                    width: 120,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          formatMoney(order.items[i].lineTotal, currency: currency),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        OrderItemReviewButton(item: order.items[i]),
                      ],
                    ),
                  ),
                ),
                if (i < order.items.length - 1) const Divider(height: 1),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _InfoRow(
                  label: 'المجموع الفرعي',
                  value: formatMoney(order.summary.subtotal, currency: currency),
                ),
                _InfoRow(
                  label: 'التوصيل',
                  value: formatMoney(order.summary.deliveryFee, currency: currency),
                ),
                if ((double.tryParse(order.summary.discountTotal) ?? 0) > 0)
                  _InfoRow(
                    label: 'الخصم',
                    value: '− ${formatMoney(order.summary.discountTotal, currency: currency)}',
                  ),
                const Divider(height: 20),
                _InfoRow(
                  label: 'الإجمالي',
                  value: formatMoney(order.summary.total, currency: currency),
                  emphasized: true,
                ),
              ],
            ),
          ),
        ),
        if (events.isNotEmpty) ...[
          const SizedBox(height: 18),
          Text(
            'مسار الطلب',
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
              child: Column(
                children: [
                  for (var i = 0; i < events.length; i++)
                    _TimelineTile(
                      event: events[i],
                      isLast: i == events.length - 1,
                    ),
                ],
              ),
            ),
          ),
        ],
        if (controller.canCancel) ...[
          const SizedBox(height: 20),
          Obx(
            () => OutlinedButton.icon(
              onPressed: controller.isCancelling.value
                  ? null
                  : () => _confirmCancel(context),
              icon: controller.isCancelling.value
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.cancel_outlined),
              label: Text(
                controller.isCancelling.value ? 'جارٍ الإلغاء…' : 'إلغاء الطلب',
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: theme.colorScheme.error,
                minimumSize: const Size.fromHeight(48),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _confirmCancel(BuildContext context) async {
    final reasonController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('إلغاء الطلب'),
        content: TextField(
          controller: reasonController,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'سبب الإلغاء (اختياري)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('تراجع'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('إلغاء الطلب'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final message = await controller.cancel(reason: reasonController.text.trim());
    reasonController.dispose();
    if (message != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  final String label;
  final String value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: emphasized ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: emphasized ? FontWeight.w800 : FontWeight.w600,
                color: emphasized ? AppColors.midnight : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineTile extends StatelessWidget {
  const _TimelineTile({required this.event, required this.isLast});

  final OrderStatusEvent event;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: AppColors.cyanInk,
                shape: BoxShape.circle,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 36,
                color: theme.colorScheme.outlineVariant,
              ),
          ],
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  orderStatusLabel(event.toStatus),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (event.note.trim().isNotEmpty)
                  Text(
                    event.note,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}