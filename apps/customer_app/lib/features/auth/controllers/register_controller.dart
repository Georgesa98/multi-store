import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/api/error_messages.dart';
import '../controllers/session_controller.dart';

class RegisterController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final fullNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();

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
      await _session.signUp(
        email: emailController.text,
        fullName: fullNameController.text,
        password: passwordController.text,
        phone: phoneController.text,
      );
      Get.offAllNamed(AppRoutes.shell);
    } catch (exception) {
      error.value = describeApiError(exception);
    } finally {
      submitting.value = false;
    }
  }

  void goToLogin() => Get.offAllNamed(AppRoutes.login);

  @override
  void onClose() {
    fullNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    super.onClose();
  }
}
