import 'package:get/get.dart';

import '../controllers/notifications_controller.dart';
import '../repositories/notification_repository.dart';

class NotificationsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => NotificationsController(Get.find<NotificationRepository>()),
      fenix: true,
    );
  }
}