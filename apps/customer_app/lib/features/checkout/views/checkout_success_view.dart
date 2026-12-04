import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../shell/controllers/shell_controller.dart';

class CheckoutSuccessView extends StatelessWidget {
  const CheckoutSuccessView({super.key});

  @override
  Widget build(BuildContext context) {
    final orderCount = int.tryParse(Get.parameters['orders'] ?? '') ?? 0;
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.cyanSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.cyanInk,
                  size: 56,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'تم تأكيد طلبك!',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                orderCount <= 1
                    ? 'سيصلك الطلب حسب جدول المتجر والتوصيل.'
                    : 'أُنشئ $orderCount طلبات من متاجر مختلفة.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 28),
              FilledButton(
                onPressed: () {
                  Get.find<ShellController>().select(2);
                  Get.until((route) => route.settings.name == AppRoutes.shell);
                },
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  backgroundColor: AppColors.midnight,
                ),
                child: const Text('متابعة الطلبات'),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () {
                  Get.find<ShellController>().select(0);
                  Get.until((route) => route.settings.name == AppRoutes.shell);
                },
                child: const Text('العودة للمتاجر'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}