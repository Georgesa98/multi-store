import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/api/error_messages.dart';
import '../repositories/auth_repository.dart';

class PasswordResetRequestController extends GetxController {
  PasswordResetRequestController(this._auth);

  final AuthRepository _auth;

  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final submitting = false.obs;
  final error = RxnString();
  final sent = false.obs;

  Future<void> submit() async {
    if (submitting.value) return;
    error.value = null;
    if (!(formKey.currentState?.validate() ?? false)) return;

    submitting.value = true;
    try {
      await _auth.requestPasswordReset(emailController.text);
      sent.value = true;
    } catch (exception) {
      error.value = describeApiError(exception);
    } finally {
      submitting.value = false;
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    super.onClose();
  }
}