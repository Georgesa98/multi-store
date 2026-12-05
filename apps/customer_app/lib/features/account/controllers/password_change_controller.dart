import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/api/error_messages.dart';
import '../../../core/utils/validators.dart';
import '../../auth/repositories/auth_repository.dart';

class PasswordChangeController extends GetxController {
  PasswordChangeController(this._auth);

  final AuthRepository _auth;

  final formKey = GlobalKey<FormState>();
  final oldPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmController = TextEditingController();

  final submitting = false.obs;
  final error = RxnString();

  String? _confirmPassword(String? value) {
    if (value == null || value.isEmpty) return 'أكّد كلمة المرور الجديدة.';
    if (value != newPasswordController.text) {
      return 'كلمتا المرور غير متطابقتين.';
    }
    return null;
  }

  Future<String?> submit() async {
    if (submitting.value) return null;
    error.value = null;
    if (!(formKey.currentState?.validate() ?? false)) return 'تحقّق من الحقول.';

    submitting.value = true;
    try {
      await _auth.changePassword(
        oldPassword: oldPasswordController.text,
        newPassword: newPasswordController.text,
      );
      return null;
    } catch (exception) {
      final message = describeApiError(exception);
      error.value = message;
      return message;
    } finally {
      submitting.value = false;
    }
  }

  String? validatePassword(String? value) => Validators.password(value);

  String? validateConfirm(String? value) => _confirmPassword(value);

  @override
  void onClose() {
    oldPasswordController.dispose();
    newPasswordController.dispose();
    confirmController.dispose();
    super.onClose();
  }
}