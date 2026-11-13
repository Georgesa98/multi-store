import 'package:get/get.dart';

import '../controllers/store_detail_controller.dart';
import '../controllers/stores_controller.dart';
import '../repositories/store_repository.dart';

class StoresBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => StoresController(Get.find<StoreRepository>()));
  }
}

class StoreDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => StoreDetailController(
        Get.find<StoreRepository>(),
        Get.parameters['slug'] ?? '',
      ),
    );
  }
}
