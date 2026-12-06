import 'package:get/get.dart';

import '../controllers/address_form_controller.dart';
import '../controllers/addresses_controller.dart';
import '../models/address.dart';
import '../repositories/address_repository.dart';

class AddressesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AddressesController(Get.find<AddressRepository>()));
  }
}

class AddressFormBinding extends Bindings {
  @override
  void dependencies() {
    final existing = Get.arguments as CustomerAddress?;
    Get.lazyPut(
      () => AddressFormController(
        Get.find<AddressRepository>(),
        existing: existing,
      ),
    );
  }
}