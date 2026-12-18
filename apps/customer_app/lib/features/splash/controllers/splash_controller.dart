import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/api/api_exception.dart';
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
    } on ApiException catch (exception) {
      if (isClosed) return;
      // جلسة قديمة + شبكة بطيئة/منقطعة: ادخل كزائر بدل حبس المستخدم على خطأ.
      if (exception.statusCode == null) {
        await _session.abandonLocalSession();
        if (isClosed) return;
        Get.offAllNamed(AppRoutes.login);
        return;
      }
      error.value = describeApiError(exception);
    } catch (exception) {
      if (isClosed) return;
      error.value = describeApiError(exception);
    }
  }
}
