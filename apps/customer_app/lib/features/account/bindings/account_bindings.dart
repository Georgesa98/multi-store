import 'package:get/get.dart';

import '../../auth/controllers/session_controller.dart';
import '../../auth/repositories/auth_repository.dart';
import '../controllers/password_change_controller.dart';
import '../controllers/profile_edit_controller.dart';

class PasswordChangeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => PasswordChangeController(Get.find<AuthRepository>()));
  }
}

class ProfileEditBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => ProfileEditController(
        Get.find<AuthRepository>(),
        Get.find<SessionController>(),
      ),
    );
  }
}