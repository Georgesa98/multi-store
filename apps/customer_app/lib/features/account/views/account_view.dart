import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../auth/controllers/session_controller.dart';
import '../../notifications/controllers/notification_badge_controller.dart';

class AccountView extends GetView<SessionController> {
  const AccountView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('حسابي')),
      body: Obx(() {
        final user = controller.currentUser.value;
        if (user == null) {
          return const Center(child: Text('لست مسجلاً للدخول.'));
        }

        final theme = Theme.of(context);
        final scheme = theme.colorScheme;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: scheme.primaryContainer,
                      child: Text(
                        user.initials,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.displayName,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            user.roleLabel,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              margin: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.alternate_email),
                    title: const Text('البريد الإلكتروني'),
                    subtitle: Text(user.email),
                  ),
                  if (user.phone.isNotEmpty)
                    ListTile(
                      leading: const Icon(Icons.phone_outlined),
                      title: const Text('رقم الهاتف'),
                      subtitle: Text(user.phone),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Card(
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.edit_outlined),
                    title: const Text('تعديل الملف الشخصي'),
                    trailing: const Icon(Icons.chevron_left),
                    onTap: () => Get.toNamed(AppRoutes.profileEdit),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.location_on_outlined),
                    title: const Text('عناوين التوصيل'),
                    trailing: const Icon(Icons.chevron_left),
                    onTap: () => Get.toNamed(AppRoutes.addresses),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.notifications_outlined),
                    title: const Text('الإشعارات'),
                    trailing: _NotificationTrailing(),
                    onTap: () async {
                      await Get.toNamed(AppRoutes.notifications);
                      if (Get.isRegistered<NotificationBadgeController>()) {
                        await Get.find<NotificationBadgeController>().refresh();
                      }
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.lock_outline),
                    title: const Text('تغيير كلمة المرور'),
                    trailing: const Icon(Icons.chevron_left),
                    onTap: () => Get.toNamed(AppRoutes.passwordChange),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Obx(() {
              // إبطال التوكن على الخادم نداء شبكة حقيقي؛ بلا مؤشر يبدو الزر
              // كأنه لم يستجب، خاصة على اتصال بطيء.
              final busy = controller.busy.value;
              return OutlinedButton.icon(
                onPressed: busy ? null : () => _confirmSignOut(context),
                icon: busy
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.logout),
                label: Text(busy ? 'جارٍ الخروج…' : 'تسجيل الخروج'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: scheme.error,
                  side: BorderSide(color: scheme.error.withValues(alpha: 0.5)),
                  minimumSize: const Size.fromHeight(48),
                ),
              );
            }),
          ],
        );
      }),
    );
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('تسجيل الخروج'),
        content: const Text('هل تريد الخروج من حسابك؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('خروج'),
          ),
        ],
      ),
    );

    if (confirmed == true) await controller.signOut();
  }
}

class _NotificationTrailing extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<NotificationBadgeController>()) {
      return const Icon(Icons.chevron_left);
    }
    final badge = Get.find<NotificationBadgeController>();
    return Obx(() {
      final count = badge.count.value;
      if (count <= 0) return const Icon(Icons.chevron_left);
      final label = count >= 99 ? '99+' : '$count';
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Badge(label: Text(label)),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_left),
        ],
      );
    });
  }
}
