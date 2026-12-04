import 'package:get/get.dart';

import '../../reviews/repositories/review_repository.dart';
import '../controllers/order_detail_controller.dart';
import '../controllers/orders_controller.dart';
import '../repositories/order_repository.dart';

class OrdersBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => OrdersController(Get.find<OrderRepository>()),
      fenix: true,
    );
  }
}

class OrderDetailBinding extends Bindings {
  @override
  void dependencies() {
    final id = Get.parameters['id'] ?? '';
    Get.lazyPut(
      () => OrderDetailController(
        Get.find<OrderRepository>(),
        Get.find<ReviewRepository>(),
        id,
      ),
    );
  }
}