import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/widgets/error_banner.dart';
import '../../../core/widgets/password_field.dart';
import '../controllers/password_change_controller.dart';

class PasswordChangeView extends GetView<PasswordChangeController> {
  const PasswordChangeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تغيير كلمة المرور')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Form(
            key: controller.formKey,
            child: Column(
              children: [
                PasswordField(
                  controller: controller.oldPasswordController,
                  label: 'كلمة المرور الحالية',
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'مطلوب' : null,
                ),
                const SizedBox(height: 12),
                PasswordField(
                  controller: controller.newPasswordController,
                  validator: controller.validatePassword,
                  label: 'كلمة المرور الجديدة',
                ),
                const SizedBox(height: 12),
                PasswordField(
                  controller: controller.confirmController,
                  validator: controller.validateConfirm,
                  label: 'تأكيد كلمة المرور الجديدة',
                ),
              ],
            ),
          ),
          Obx(() {
            final message = controller.error.value;
            if (message == null) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: 16),
              child: ErrorBanner(message: message),
            );
          }),
          const SizedBox(height: 24),
          Obx(
            () => SizedBox(
              height: 52,
              child: FilledButton(
                onPressed: controller.submitting.value
                    ? null
                    : () async {
                        final err = await controller.submit();
                        if (err == null && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('تم تحديث كلمة المرور.'),
                            ),
                          );
                          Get.back();
                        }
                      },
                child: controller.submitting.value
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('حفظ'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}