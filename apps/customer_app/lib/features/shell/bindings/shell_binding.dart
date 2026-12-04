import 'package:get/get.dart';

import '../../orders/bindings/orders_bindings.dart';
import '../../stores/bindings/stores_bindings.dart';
import '../controllers/shell_controller.dart';

class ShellBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(ShellController.new);
    StoresBinding().dependencies();
    OrdersBinding().dependencies();
  }
}
