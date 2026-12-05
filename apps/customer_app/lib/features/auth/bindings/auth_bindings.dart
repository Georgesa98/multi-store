import 'package:get/get.dart';

import '../controllers/login_controller.dart';
import '../controllers/password_reset_confirm_controller.dart';
import '../controllers/password_reset_request_controller.dart';
import '../controllers/register_controller.dart';
import '../repositories/auth_repository.dart';

class LoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(LoginController.new);
  }
}

class RegisterBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(RegisterController.new);
  }
}

class PasswordResetRequestBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => PasswordResetRequestController(Get.find<AuthRepository>()),
    );
  }
}

class PasswordResetConfirmBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => PasswordResetConfirmController(Get.find<AuthRepository>()),
    );
  }
}
