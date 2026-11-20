import 'package:get/get.dart';

import '../../../core/api/error_messages.dart';
import '../models/product.dart';
import '../repositories/catalog_repository.dart';

/// صفحة منتج واحد داخل متجر.
class ProductDetailController extends GetxController {
  ProductDetailController(
    this._repository,
    this.storeSlug,
    this.productSlug,
    this.currencyCode,
  );

  final CatalogRepository _repository;
  final String storeSlug;
  final String productSlug;
  final String currencyCode;

  final detail = Rxn<ProductDetail>();
  final isLoading = true.obs;
  final error = RxnString();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    error.value = null;
    try {
      detail.value = await _repository.product(storeSlug, productSlug);
    } catch (exception) {
      error.value = describeApiError(exception);
    } finally {
      isLoading.value = false;
    }
  }
}
