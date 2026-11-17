import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/app_error_view.dart';
import '../controllers/splash_controller.dart';

class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        final error = controller.error.value;
        if (error != null) {
          return AppErrorView(message: error, onRetry: controller.start);
        }

        return const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _SplashMark(),
              SizedBox(height: 16),
              Text(
                'متعدد المتاجر',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 24),
              CircularProgressIndicator(),
            ],
          ),
        );
      }),
    );
  }
}

/// علامة التطبيق: مربع كحلي ورمز سماوي، نفس ترويسة الدخول.
class _SplashMark extends StatelessWidget {
  const _SplashMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 96,
      width: 96,
      decoration: BoxDecoration(
        color: AppColors.midnight,
        borderRadius: BorderRadius.circular(28),
      ),
      child: const Icon(
        Icons.storefront_outlined,
        size: 52,
        color: AppColors.cyan,
      ),
    );
  }
}
