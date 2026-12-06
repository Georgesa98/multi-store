import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../controllers/notifications_controller.dart';
import '../models/notification.dart';

class NotificationsView extends GetView<NotificationsController> {
  const NotificationsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الإشعارات'),
        actions: [
          Obx(() {
            if (controller.unreadCount <= 0) return const SizedBox.shrink();
            return TextButton(
              onPressed: controller.busy.value ? null : controller.markAllRead,
              child: const Text('قراءة الكل'),
            );
          }),
        ],
      ),
      body: Obx(() {
        final error = controller.error.value;

        if (error != null && controller.items.isEmpty) {
          return AppErrorView(message: error, onRetry: () => controller.load(refresh: true));
        }

        if (controller.isFirstLoad.value && controller.items.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.items.isEmpty) {
          return const EmptyState(
            icon: Icons.notifications_none_outlined,
            title: 'لا توجد إشعارات',
            message: 'ستصلك تنبيهات الطلبات والتحديثات هنا.',
          );
        }

        return RefreshIndicator(
          onRefresh: () => controller.load(refresh: true),
          child: ListView.separated(
            controller: controller.scrollController,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount:
                controller.items.length + (controller.hasMore.value ? 1 : 0),
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              if (index >= controller.items.length) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                );
              }
              final item = controller.items[index];
              return _NotificationTile(item: item);
            },
          ),
        );
      }),
    );
  }
}

class _NotificationTile extends GetView<NotificationsController> {
  const _NotificationTile({required this.item});

  final AppNotification item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      color: item.isUnread ? theme.colorScheme.surfaceContainerLow : null,
      child: InkWell(
        onTap: () => controller.open(item),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight:
                            item.isUnread ? FontWeight.w800 : FontWeight.w600,
                      ),
                    ),
                  ),
                  if (item.isUnread)
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFF00D4FF),
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                item.displayBody,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}