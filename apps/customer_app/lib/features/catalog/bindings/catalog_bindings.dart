import 'package:get/get.dart';

import '../../auth/controllers/session_controller.dart';
import '../../cart/controllers/cart_session_controller.dart';
import '../controllers/catalog_controller.dart';
import '../controllers/product_detail_controller.dart';
import '../../stores/repositories/store_repository.dart';
import '../repositories/catalog_repository.dart';

/// اسم المتجر وعملته يصلان كوسائط مسار حتى لا نعيد جلب صفحة المتجر كاملة
/// لمجرد عرض العنوان ورمز العملة.
class CatalogBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => CatalogController(
        Get.find<CatalogRepository>(),
        Get.find<StoreRepository>(),
        Get.parameters['slug'] ?? '',
        Get.parameters['store'] ?? '',
        Get.parameters['name'] ?? 'المتجر',
        Get.parameters['currency'] ?? 'SYP',
      ),
    );
  }
}

class ProductDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => ProductDetailController(
        Get.find<CatalogRepository>(),
        Get.find<StoreRepository>(),
        Get.find<CartSessionController>(),
        Get.find<SessionController>(),
        Get.parameters['slug'] ?? '',
        Get.parameters['store'] ?? '',
        Get.parameters['product'] ?? '',
        Get.parameters['currency'] ?? 'SYP',
      ),
    );
  }
}
