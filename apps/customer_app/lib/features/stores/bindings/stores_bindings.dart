import 'package:get/get.dart';

import '../../marketplace/controllers/marketplace_controller.dart';
import '../../marketplace/repositories/marketplace_repository.dart';
import '../controllers/store_detail_controller.dart';
import '../controllers/store_reviews_controller.dart';
import '../controllers/stores_controller.dart';
import '../repositories/store_repository.dart';

class StoresBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => StoresController(Get.find<StoreRepository>()));
    Get.lazyPut(
      () => MarketplaceController(Get.find<MarketplaceRepository>()),
    );
  }
}

class StoreReviewsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => StoreReviewsController(
        Get.find<StoreRepository>(),
        Get.parameters['slug'] ?? '',
        Get.parameters['name'] ?? 'المتجر',
      ),
    );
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
