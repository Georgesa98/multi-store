import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/api/error_messages.dart';
import 'session_controller.dart';

class LoginController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final submitting = false.obs;
  final error = RxnString();

  SessionController get _session => Get.find<SessionController>();

  Future<void> submit() async {
    if (submitting.value) return;

    error.value = null;
    if (!(formKey.currentState?.validate() ?? false)) return;

    FocusManager.instance.primaryFocus?.unfocus();
    submitting.value = true;
    try {
      await _session.signIn(
        email: emailController.text,
        password: passwordController.text,
      );
      Get.offAllNamed(AppRoutes.shell);
    } catch (exception) {
      error.value = describeApiError(exception);
    } finally {
      submitting.value = false;
    }
  }

  void goToRegister() => Get.toNamed(AppRoutes.register);

  void goToPasswordReset() => Get.toNamed(AppRoutes.passwordReset);

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
