import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/api/error_messages.dart';
import '../../../core/utils/validators.dart';
import '../repositories/auth_repository.dart';

class PasswordResetConfirmController extends GetxController {
  PasswordResetConfirmController(this._auth);

  final AuthRepository _auth;

  final formKey = GlobalKey<FormState>();
  final uidController = TextEditingController();
  final tokenController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();

  final submitting = false.obs;
  final error = RxnString();
  final done = false.obs;

  @override
  void onInit() {
    super.onInit();
    final params = Get.parameters;
    final uid = params['uid'] ?? '';
    final token = params['token'] ?? '';
    if (uid.isNotEmpty) uidController.text = uid;
    if (token.isNotEmpty) tokenController.text = token;
  }

  String? validateConfirm(String? value) {
    if (value == null || value.isEmpty) return 'أكّد كلمة المرور.';
    if (value != passwordController.text) return 'كلمتا المرور غير متطابقتين.';
    return null;
  }

  Future<void> submit() async {
    if (submitting.value) return;
    error.value = null;
    if (!(formKey.currentState?.validate() ?? false)) return;

    submitting.value = true;
    try {
      await _auth.confirmPasswordReset(
        uid: uidController.text,
        token: tokenController.text,
        newPassword: passwordController.text,
      );
      done.value = true;
    } catch (exception) {
      error.value = describeApiError(exception);
    } finally {
      submitting.value = false;
    }
  }

  void goToLogin() => Get.offAllNamed(AppRoutes.login);

  String? validatePassword(String? value) => Validators.password(value);

  @override
  void onClose() {
    uidController.dispose();
    tokenController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    super.onClose();
  }
}