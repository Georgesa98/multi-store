import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/api/error_messages.dart';
import '../../auth/controllers/session_controller.dart';
import '../../auth/repositories/auth_repository.dart';

class ProfileEditController extends GetxController {
  ProfileEditController(this._auth, this._session);

  final AuthRepository _auth;
  final SessionController _session;

  late final TextEditingController nameController;
  late final TextEditingController phoneController;
  final saving = false.obs;
  final error = RxnString();

  @override
  void onInit() {
    super.onInit();
    final user = _session.currentUser.value;
    nameController = TextEditingController(text: user?.fullName ?? '');
    phoneController = TextEditingController(text: user?.phone ?? '');
  }

  Future<String?> save() async {
    final name = nameController.text.trim();
    if (name.isEmpty) return 'أدخل الاسم الكامل.';

    saving.value = true;
    error.value = null;
    try {
      await _auth.updateProfile(
        fullName: name,
        phone: phoneController.text.trim(),
      );
      await _session.reloadProfile();
      return null;
    } catch (exception) {
      final message = describeApiError(exception);
      error.value = message;
      return message;
    } finally {
      saving.value = false;
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    super.onClose();
  }
}