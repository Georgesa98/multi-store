import 'package:get/get.dart';

import '../../auth/controllers/session_controller.dart';
import '../repositories/notification_repository.dart';

/// عدد الإشعارات غير المقروءة للشارة في الشريط السفلي والحساب.
class NotificationBadgeController extends GetxController {
  NotificationBadgeController(this._repository, this._session);

  final NotificationRepository _repository;
  final SessionController _session;

  final count = 0.obs;
  final loading = false.obs;

  @override
  void onInit() {
    super.onInit();
    ever(_session.currentUser, (_) => refresh());
    refresh();
  }

  @override
  Future<void> refresh() async {
    if (!_session.isSignedIn) {
      count.value = 0;
      return;
    }
    loading.value = true;
    try {
      count.value = await _repository.unreadBadgeCount();
    } catch (_) {
      // الشارة اختيارية؛ فشلها لا يعطّل التطبيق.
    } finally {
      loading.value = false;
    }
  }

  void clear() => count.value = 0;
}