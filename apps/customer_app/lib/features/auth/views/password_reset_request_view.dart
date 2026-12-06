import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_brand_header.dart';
import '../../../core/widgets/error_banner.dart';
import '../controllers/password_reset_request_controller.dart';

class PasswordResetRequestView extends GetView<PasswordResetRequestController> {
  const PasswordResetRequestView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('نسيان كلمة المرور')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Obx(() {
                if (controller.sent.value) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const AppBrandHeader(
                        subtitle: 'تحقّق من بريدك',
                      ),
                      const SizedBox(height: 24),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            'إذا كان البريد مسجّلاً لدينا، أرسلنا رابط إعادة '
                            'التعيين. افتح الرابط من هاتفك أو أدخل الرمز يدوياً '
                            'من شاشة «إكمال إعادة التعيين».',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: () => Get.toNamed(AppRoutes.passwordResetConfirm),
                        child: const Text('إكمال إعادة التعيين'),
                      ),
                      TextButton(
                        onPressed: () => Get.offAllNamed(AppRoutes.login),
                        child: const Text('العودة لتسجيل الدخول'),
                      ),
                    ],
                  );
                }

                return Form(
                  key: controller.formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const AppBrandHeader(
                        subtitle: 'أدخل بريدك لنرسل رابط إعادة التعيين',
                      ),
                      const SizedBox(height: 28),
                      TextFormField(
                        controller: controller.emailController,
                        keyboardType: TextInputType.emailAddress,
                        validator: Validators.email,
                        decoration: const InputDecoration(
                          labelText: 'البريد الإلكتروني',
                          prefixIcon: Icon(Icons.alternate_email),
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
                                : controller.submit,
                            child: controller.submitting.value
                                ? const SizedBox(
                                    height: 22,
                                    width: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text('إرسال الرابط'),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}