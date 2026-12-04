import 'package:get/get.dart';

import '../../auth/controllers/session_controller.dart';
import '../../auth/repositories/auth_repository.dart';
import '../controllers/profile_edit_controller.dart';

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