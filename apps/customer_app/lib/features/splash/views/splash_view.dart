import 'package:flutter/material.dart';
import 'package:get/get.dart';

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
              Icon(Icons.storefront_outlined, size: 72),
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
