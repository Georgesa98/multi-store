import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/widgets/error_banner.dart';
import '../../../core/widgets/password_field.dart';
import '../controllers/password_reset_confirm_controller.dart';

class PasswordResetConfirmView extends GetView<PasswordResetConfirmController> {
  const PasswordResetConfirmView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إكمال إعادة التعيين')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          children: [
            Obx(() {
              if (controller.done.value) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.check_circle_outline, size: 56),
                    const SizedBox(height: 16),
                    Text(
                      'تم تحديث كلمة المرور.',
                      style: Theme.of(context).textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: controller.goToLogin,
                      child: const Text('تسجيل الدخول'),
                    ),
                  ],
                );
              }

              return Form(
                key: controller.formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'الصق القيم من رابط البريد: معرّف المستخدم والرمز.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: controller.uidController,
                      decoration: const InputDecoration(
                        labelText: 'معرّف المستخدم (uid)',
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: controller.tokenController,
                      decoration: const InputDecoration(
                        labelText: 'الرمز (token)',
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
                    ),
                    const SizedBox(height: 12),
                    PasswordField(
                      controller: controller.passwordController,
                      validator: controller.validatePassword,
                      label: 'كلمة المرور الجديدة',
                    ),
                    const SizedBox(height: 12),
                    PasswordField(
                      controller: controller.confirmController,
                      validator: controller.validateConfirm,
                      label: 'تأكيد كلمة المرور',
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
                              : controller.submit,
                          child: controller.submitting.value
                              ? const SizedBox(
                                  height: 22,
                                  width: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('حفظ كلمة المرور'),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}