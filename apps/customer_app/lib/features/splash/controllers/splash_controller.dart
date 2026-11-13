import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/api/error_messages.dart';
import '../../auth/controllers/session_controller.dart';

/// تقرّر شاشة البداية: جلسة صالحة → التطبيق، وإلا → الدخول.
class SplashController extends GetxController {
  final error = RxnString();

  SessionController get _session => Get.find<SessionController>();

  @override
  void onInit() {
    super.onInit();
    start();
  }

  Future<void> start() async {
    error.value = null;
    try {
      final signedIn = await _session.restore();
      if (isClosed) return;
      Get.offAllNamed(signedIn ? AppRoutes.shell : AppRoutes.login);
    } catch (exception) {
      if (isClosed) return;
      error.value = describeApiError(exception);
    }
  }
}
