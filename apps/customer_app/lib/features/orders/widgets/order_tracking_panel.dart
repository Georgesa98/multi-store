import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../controllers/order_detail_controller.dart';
import 'courier_tracking_map.dart';

class OrderTrackingPanel extends GetView<OrderDetailController> {
  const OrderTrackingPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Obx(() {
    if (!controller.canTrack) return const SizedBox.shrink();

    final error = controller.trackingError.value;
    final lat = controller.courierLat.value;
    final lng = controller.courierLng.value;
    final hasLocation = lat != null && lng != null;
    final eta = controller.etaMinutes.value;
    final active = controller.trackingActive.value;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.delivery_dining_outlined,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'تتبّع التوصيل',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (active)
                  const SizedBox(
                    width: 10,
                    height: 10,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Color(0xFF22C55E),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              controller.liveStatusLabel,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            if (hasLocation ||
                controller.order.value?.deliveryLat != null) ...[
              const SizedBox(height: 12),
              CourierTrackingMap(
                courierLat: lat,
                courierLng: lng,
                destinationLat: controller.order.value?.deliveryLat,
                destinationLng: controller.order.value?.deliveryLng,
              ),
            ],
            if (eta != null) ...[
              const SizedBox(height: 4),
              Text(
                'الوقت المتوقّع: حوالي $eta دقيقة',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.cyanInk,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            if (error != null) ...[
              const SizedBox(height: 8),
              Text(
                error,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
            const SizedBox(height: 12),
            FilledButton.tonal(
              onPressed: active ? null : controller.connectTracking,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(44),
              ),
              child: Text(active ? 'متصل بالتتبّع…' : 'بدء التتبّع المباشر'),
            ),
          ],
        ),
      ),
    );
    });
  }
}