import 'package:get/get.dart';

import '../../addresses/repositories/address_repository.dart';
import '../../cart/controllers/cart_session_controller.dart';
import '../controllers/checkout_controller.dart';
import '../repositories/checkout_repository.dart';

class CheckoutBinding extends Bindings {
  @override
  void dependencies() {
    final cart = Get.find<CartSessionController>();
    final storeIds =
        cart.activeCarts.map((c) => c.store.id).where((id) => id.isNotEmpty).toList();
    Get.lazyPut(
      () => CheckoutController(
        Get.find<CheckoutRepository>(),
        Get.find<AddressRepository>(),
        cart,
        storeIds,
      ),
    );
  }
}